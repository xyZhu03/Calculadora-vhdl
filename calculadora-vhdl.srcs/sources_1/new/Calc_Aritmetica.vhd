library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Calc_Fisica is
    Port (
        clk        : in  STD_LOGIC;
        btnU       : in  STD_LOGIC; 
        btnC       : in  STD_LOGIC; 
        btnD       : in  STD_LOGIC; 
        sw         : in  STD_LOGIC_VECTOR (7 downto 0);
        led        : out STD_LOGIC_VECTOR (15 downto 0);
        disp_val   : out STD_LOGIC_VECTOR (15 downto 0);
        
        dbg_reg_A  : out signed(7 downto 0);
        dbg_reg_B  : out signed(7 downto 0);
        dbg_reg_Op : out std_logic_vector(2 downto 0);
        fase_A     : out std_logic;
        fase_Op    : out std_logic;
        fase_B     : out std_logic;
        fase_Res   : out std_logic;
        error_math : out std_logic 
    );
end Calc_Fisica;

architecture Hardware_Real of Calc_Fisica is

    component Sum_Res_Nb Generic ( N : integer ); Port ( A, B : in STD_LOGIC_VECTOR (N-1 downto 0); Resta : in STD_LOGIC; Res : out STD_LOGIC_VECTOR (N-1 downto 0)); end component;
    component Multiplicador_Nb Generic ( N : integer ); Port ( A, B : in STD_LOGIC_VECTOR (N-1 downto 0); Res : out STD_LOGIC_VECTOR ((2*N)-1 downto 0)); end component;
    component Divisor_Nb Generic ( N : integer ); Port ( A, B : in STD_LOGIC_VECTOR (N-1 downto 0); Cociente, Resto : out STD_LOGIC_VECTOR (N-1 downto 0); Err_Div_Cero : out STD_LOGIC ); end component;
    
    component Potencia_Secuencial
        Port (
            clk     : in STD_LOGIC;
            start   : in STD_LOGIC;
            A       : in STD_LOGIC_VECTOR (7 downto 0);
            B       : in STD_LOGIC_VECTOR (7 downto 0);
            done    : out STD_LOGIC;
            err_ovf : out STD_LOGIC;
            Res     : out STD_LOGIC_VECTOR (15 downto 0)
        );
    end component;

    signal reg_A     : signed(7 downto 0) := (others => '0');
    signal reg_B     : signed(7 downto 0) := (others => '0');
    signal reg_Op    : std_logic_vector(2 downto 0) := "000";
    signal Res_Final : signed(15 downto 0) := (others => '0'); 
    signal Err_sig   : std_logic := '0';

    signal A_ext_16, B_ext_16 : std_logic_vector(15 downto 0);
    signal alu_Res_SumRest    : std_logic_vector(15 downto 0); 
    
    signal alu_Resta_Ctrl     : std_logic;
    signal alu_Res_Mult       : std_logic_vector(15 downto 0);
    signal alu_Res_Div        : std_logic_vector(7 downto 0);
    signal alu_Resto_Div      : std_logic_vector(7 downto 0);
    signal alu_Err_Div        : std_logic;
    
    signal alu_Res_Pot        : std_logic_vector(15 downto 0);
    signal start_pot          : std_logic := '0';
    signal done_pot           : std_logic;
    signal alu_Err_Pot        : std_logic; 

    type state_type is (LEER_A, ESPERAR_SOLTAR_A, LEER_OP, ESPERAR_SOLTAR_OP, LEER_B, ESPERAR_POTENCIA, MOSTRAR_RES, ESPERAR_SOLTAR_RES);
    signal estado_actual : state_type := LEER_A;

begin
    dbg_reg_A  <= signed(sw) when estado_actual = LEER_A  else reg_A;
    dbg_reg_Op <= sw(2 downto 0) when estado_actual = LEER_OP else reg_Op;
    dbg_reg_B  <= signed(sw) when estado_actual = LEER_B  else reg_B;
    
    fase_A   <= '1' when (estado_actual = LEER_A or estado_actual = ESPERAR_SOLTAR_A) else '0';
    fase_Op  <= '1' when (estado_actual = LEER_OP or estado_actual = ESPERAR_SOLTAR_OP) else '0';
    fase_B   <= '1' when estado_actual = LEER_B else '0';
    fase_Res <= '1' when (estado_actual = MOSTRAR_RES or estado_actual = ESPERAR_SOLTAR_RES or estado_actual = ESPERAR_POTENCIA) else '0';
    
    error_math <= Err_sig; 

    process(estado_actual, sw, reg_A, reg_B, reg_Op, Res_Final)
    begin
        case estado_actual is
            when LEER_A => disp_val <= std_logic_vector(resize(signed(sw), 16));
            when ESPERAR_SOLTAR_A => disp_val <= std_logic_vector(resize(reg_A, 16));
            when LEER_OP => disp_val <= std_logic_vector(resize(unsigned(sw(2 downto 0)), 16));
            when ESPERAR_SOLTAR_OP => disp_val <= std_logic_vector(resize(unsigned(reg_Op), 16));
            when LEER_B => disp_val <= std_logic_vector(resize(signed(sw), 16));
            when ESPERAR_POTENCIA => disp_val <= std_logic_vector(resize(reg_B, 16));
            when MOSTRAR_RES | ESPERAR_SOLTAR_RES => disp_val <= std_logic_vector(Res_Final);
        end case;
    end process;

    led <= std_logic_vector(Res_Final);

    A_ext_16 <= std_logic_vector(resize(reg_A, 16));
    B_ext_16 <= std_logic_vector(resize(signed(sw), 16));

    alu_Resta_Ctrl <= '1' when reg_Op = "001" else '0';

    ALU_Sum_Resta_Inst: Sum_Res_Nb generic map ( N => 16 ) port map(A => A_ext_16, B => B_ext_16, Resta => alu_Resta_Ctrl, Res => alu_Res_SumRest);
    ALU_Mult_Inst: Multiplicador_Nb generic map ( N => 8 ) port map(A => std_logic_vector(reg_A), B => sw, Res => alu_Res_Mult);
    ALU_Div_Inst: Divisor_Nb generic map ( N => 8 ) port map(A => std_logic_vector(reg_A), B => sw, Cociente => alu_Res_Div, Resto => alu_Resto_Div, Err_Div_Cero => alu_Err_Div);
    
    -- CORREGIDO: B conectado a reg_B en lugar de sw
    ALU_Pot_Inst: Potencia_Secuencial port map(clk => clk, start => start_pot, A => std_logic_vector(reg_A), B => std_logic_vector(reg_B), done => done_pot, err_ovf => alu_Err_Pot, Res => alu_Res_Pot);

    process(clk, btnD)
    begin
        if btnD = '1' then
            estado_actual <= LEER_A; 
            reg_A <= (others => '0'); 
            reg_B <= (others => '0'); 
            reg_Op <= "000"; 
            Res_Final <= (others => '0'); 
            Err_sig <= '0';
            start_pot <= '0';
            
        elsif rising_edge(clk) then
            case estado_actual is
                when LEER_A => if btnU = '1' then reg_A <= signed(sw); estado_actual <= ESPERAR_SOLTAR_A; end if;
                when ESPERAR_SOLTAR_A => if btnU = '0' then estado_actual <= LEER_OP; end if;
                when LEER_OP => if btnU = '1' then reg_Op <= sw(2 downto 0); estado_actual <= ESPERAR_SOLTAR_OP; end if;
                when ESPERAR_SOLTAR_OP => if btnU = '0' then estado_actual <= LEER_B; end if;
                
                when LEER_B =>
                    if btnC = '1' then 
                        reg_B <= signed(sw);
                        Err_sig <= '0';
                        
                        if reg_Op = "011" then 
                            start_pot <= '1';
                            estado_actual <= ESPERAR_POTENCIA;
                        else
                            case reg_Op is
                                when "000" | "001" => Res_Final <= signed(alu_Res_SumRest);
                                when "010" => Res_Final <= signed(alu_Res_Mult);
                                when "100" => 
                                    if alu_Err_Div = '1' then Err_sig <= '1'; Res_Final <= (others => '0');
                                    else Res_Final <= resize(signed(alu_Res_Div), 16); end if;
                                when "101" => 
                                    if alu_Err_Div = '1' then Err_sig <= '1'; Res_Final <= (others => '0');
                                    else Res_Final <= resize(signed(alu_Resto_Div), 16); end if;
                                when others => null;
                            end case;
                            estado_actual <= MOSTRAR_RES;
                        end if;
                    end if;

                when ESPERAR_POTENCIA =>
                    if done_pot = '1' then
                        start_pot <= '0';
                        if alu_Err_Pot = '1' then
                            Err_sig <= '1';
                            Res_Final <= (others => '0');
                        else
                            Res_Final <= signed(alu_Res_Pot);
                        end if;
                        estado_actual <= MOSTRAR_RES;
                    end if;
                    
                when MOSTRAR_RES => 
                    if btnC = '0' then estado_actual <= ESPERAR_SOLTAR_RES; end if;
                    
                when ESPERAR_SOLTAR_RES =>
                    if btnU = '1' then 
                        reg_A <= resize(Res_Final, 8); 
                        Err_sig <= '0'; -- APAGAMOS ERROR FANTASMA
                        estado_actual <= ESPERAR_SOLTAR_A; 
                    end if;
            end case;
        end if;
    end process;
end Hardware_Real;