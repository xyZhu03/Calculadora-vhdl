library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_Teclado_ALU_Nativo is
end tb_Teclado_ALU_Nativo;

architecture behavior of tb_Teclado_ALU_Nativo is
    -- Señales globales
    signal clk      : std_logic := '0';
    signal btnU, btnC, btnD : std_logic := '0';

    -- Señales del teclado
    signal filas    : std_logic_vector(3 downto 0);
    signal columnas : std_logic_vector(3 downto 0);

    -- Señales de la ALU (Ajustadas a tu versión de 8/16 bits)
    signal led      : std_logic_vector(15 downto 0);
    signal disp_val : std_logic_vector(15 downto 0);

    -- Cables internos copiados del TOP para el Cerebro Casio
    signal s_btnU_limpio, s_btnC_limpio : STD_LOGIC;
    signal s_btnU_reg, s_btnC_reg : STD_LOGIC := '0';
    signal s_pulso_enter, s_pulso_reset : STD_LOGIC;
    
    signal s_tecla_detectada : STD_LOGIC_VECTOR(4 downto 0);
    signal s_tecla_pulsada, s_tecla_pulsada_limpia : STD_LOGIC;
    signal s_tecla_reg : STD_LOGIC := '0';
    signal s_pulso_teclado : STD_LOGIC;
    
    -- ¡CORREGIDO A 8 BITS!
    signal s_acumulador : STD_LOGIC_VECTOR(7 downto 0) := (others => '0');
    signal s_op_val     : STD_LOGIC_VECTOR(7 downto 0) := (others => '0');
    signal s_seq_state  : integer range 0 to 4 := 0;
    
    signal s_auto_enter, s_auto_calc, s_auto_reset : STD_LOGIC := '0';
    signal s_limpiar_acumulador : STD_LOGIC := '0';
    signal s_enter_final, s_calc_final, s_reset_final : STD_LOGIC;

    constant clk_period : time := 10 ns;
    signal end_sim : boolean := false;

    -- Interruptores virtuales para emular los dedos humanos
    signal dedo_1, dedo_2, dedo_mas, dedo_5, dedo_igual : std_logic := '0';

begin
    -- 1. RELOJ DE 100 MHz
    clk_process :process
    begin
        while not end_sim loop clk <= '0'; wait for clk_period/2; clk <= '1'; wait for clk_period/2; end loop;
        wait;
    end process;

    -- 2. INSTANCIAMOS TUS MÓDULOS ORIGINALES (Tiempos de espera reales)
    U1: entity work.Antirrebote generic map ( TIEMPO_ESPERA => 100000 ) port map ( clk => clk, btn_in => btnU, btn_out => s_btnU_limpio );
    U2: entity work.Antirrebote generic map ( TIEMPO_ESPERA => 100000 ) port map ( clk => clk, btn_in => btnC, btn_out => s_btnC_limpio );
    
    U_Teclado: entity work.Escaner_Teclado port map ( clk => clk, filas => filas, columnas => columnas, tecla_detectada => s_tecla_detectada, pulsado => s_tecla_pulsada );
    U_Anti_Teclado: entity work.Antirrebote generic map ( TIEMPO_ESPERA => 100000 ) port map ( clk => clk, btn_in => s_tecla_pulsada, btn_out => s_tecla_pulsada_limpia );

    -- El sw ya encaja perfectamente en tu ALU
    U3: entity work.Calc_Fisica port map (
            clk => clk, btnU => s_enter_final, btnC => s_calc_final, btnD => s_reset_final, 
            sw => s_acumulador, led => led, disp_val => disp_val,
            dbg_reg_A => open, dbg_reg_B => open, dbg_reg_Op => open,
            fase_A => open, fase_Op => open, fase_B => open, fase_Res => open, error_math => open
        );

    -- 3. DETECCIÓN DE FLANCOS (El mismo de tu Top)
    process(clk)
    begin
        if rising_edge(clk) then
            s_btnU_reg <= s_btnU_limpio; s_btnC_reg <= s_btnC_limpio; s_tecla_reg <= s_tecla_pulsada_limpia;
        end if;
    end process;
    
    s_pulso_enter   <= s_btnU_limpio and not s_btnU_reg;
    s_pulso_reset   <= s_btnC_limpio and not s_btnC_reg;
    s_pulso_teclado <= s_tecla_pulsada_limpia and not s_tecla_reg;
    
    s_enter_final <= s_pulso_enter or s_auto_enter;
    s_calc_final  <= s_pulso_reset or s_auto_calc;
    s_reset_final <= btnD or s_auto_reset;

    -- 4. EL CEREBRO CASIO (Lógica de 8 bits)
    process(clk)
        variable v_temp : integer;
    begin
        if rising_edge(clk) then
            s_auto_enter <= '0'; s_auto_calc  <= '0'; s_auto_reset <= '0';
            
            if s_limpiar_acumulador = '1' then s_acumulador <= (others => '0'); s_limpiar_acumulador <= '0'; end if;

            if s_seq_state = 1 then s_auto_enter <= '1'; s_seq_state <= 2;
            elsif s_seq_state = 2 then s_acumulador <= s_op_val; s_seq_state <= 3;
            elsif s_seq_state = 3 then s_auto_enter <= '1'; s_seq_state <= 4;
            elsif s_seq_state = 4 then s_limpiar_acumulador <= '1'; s_seq_state <= 0;
            end if;

            if s_pulso_teclado = '1' and s_seq_state = 0 then
                if unsigned(s_tecla_detectada) <= 9 then
                    v_temp := to_integer(signed(s_acumulador)) * 10 + to_integer(unsigned(s_tecla_detectada));
                    if v_temp > 127 then s_acumulador <= "01111111";
                    elsif v_temp < -128 then s_acumulador <= "10000000";
                    else s_acumulador <= std_logic_vector(to_signed(v_temp, 8)); end if;
                elsif unsigned(s_tecla_detectada) >= 10 and unsigned(s_tecla_detectada) <= 13 then
                    s_op_val <= std_logic_vector(to_unsigned(to_integer(unsigned(s_tecla_detectada)) - 10, 8));
                    s_seq_state <= 1; 
                elsif unsigned(s_tecla_detectada) = 14 then
                    s_auto_reset <= '1'; s_limpiar_acumulador <= '1';
                elsif unsigned(s_tecla_detectada) = 15 then
                    s_auto_calc <= '1'; s_limpiar_acumulador <= '1';
                end if;
            end if;

            if s_pulso_enter = '1' or s_pulso_reset = '1' or btnD = '1' then s_limpiar_acumulador <= '1'; end if;
        end if;
    end process;

    -- 5. CABLEADO FÍSICO DEL TECLADO
    process(columnas, dedo_1, dedo_2, dedo_mas, dedo_5, dedo_igual)
    begin
        filas <= "1111"; -- En reposo, pull-ups a '1'
        if dedo_1 = '1' then filas(3) <= columnas(3); end if;     -- 1
        if dedo_2 = '1' then filas(3) <= columnas(2); end if;     -- 2
        if dedo_mas = '1' then filas(3) <= columnas(0); end if;   -- A(+)
        if dedo_5 = '1' then filas(2) <= columnas(2); end if;     -- 5
        if dedo_igual = '1' then filas(0) <= columnas(2); end if; -- F(=)
    end process;

    -- 6. LA PRUEBA DEFINITIVA (Milisegundos de duración real)
    stim_proc: process
    begin        
        wait for 100 ns;
        
        btnD <= '1'; wait for 2 ms; btnD <= '0'; wait for 2 ms;

        report "PULSANDO TECLA 1...";
        dedo_1 <= '1'; wait for 5 ms; dedo_1 <= '0'; wait for 5 ms;
        
        report "PULSANDO TECLA 2...";
        dedo_2 <= '1'; wait for 5 ms; dedo_2 <= '0'; wait for 5 ms;
        
        report "PULSANDO TECLA +...";
        dedo_mas <= '1'; wait for 5 ms; dedo_mas <= '0'; wait for 5 ms;
        
        report "PULSANDO TECLA 5...";
        dedo_5 <= '1'; wait for 5 ms; dedo_5 <= '0'; wait for 5 ms;
        
        report "PULSANDO TECLA = (Calculando)...";
        dedo_igual <= '1'; wait for 5 ms; dedo_igual <= '0'; wait for 5 ms;
        
        report "SIMULACION TERMINADA.";
        end_sim <= true; 
        wait;
    end process;
end behavior;