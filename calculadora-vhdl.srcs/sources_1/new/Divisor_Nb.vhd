library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Divisor_Nb is
    Generic ( N : integer := 8 );
    Port ( A            : in  STD_LOGIC_VECTOR (N-1 downto 0);
           B            : in  STD_LOGIC_VECTOR (N-1 downto 0);
           Cociente     : out STD_LOGIC_VECTOR (N-1 downto 0);
           Resto        : out STD_LOGIC_VECTOR (N-1 downto 0);
           Err_Div_Cero : out STD_LOGIC );
end Divisor_Nb;

architecture Estructural_Puro of Divisor_Nb is

    component Sum_Res_Nb
        Generic ( N : integer );
        Port ( A, B : in STD_LOGIC_VECTOR (N-1 downto 0); Resta : in STD_LOGIC; Res : out STD_LOGIC_VECTOR (N-1 downto 0));
    end component;

    signal A_neg, B_neg : std_logic_vector(N-1 downto 0);
    signal A_abs, B_abs : std_logic_vector(N-1 downto 0);
    signal signo_Q      : std_logic;

    type matriz_N is array (N downto 0) of std_logic_vector(N-1 downto 0);
    signal P : matriz_N;

    type matriz_Np1 is array (N-1 downto 0) of std_logic_vector(N downto 0);
    signal Sub_Res : matriz_Np1; 

    signal Q_interno : std_logic_vector(N-1 downto 0);
    signal Q_neg     : std_logic_vector(N-1 downto 0);
    signal B_is_zero : std_logic;

    -- Señal estática para evitar cuelgues al iniciar
    signal ceros_N : std_logic_vector(N-1 downto 0) := (others => '0');

begin
    signo_Q <= A(N-1) xor B(N-1);
    
    Comp2_A: Sum_Res_Nb generic map(N => N) port map(A => ceros_N, B => A, Resta => '1', Res => A_neg);
    A_abs <= A when A(N-1) = '0' else A_neg;

    Comp2_B: Sum_Res_Nb generic map(N => N) port map(A => ceros_N, B => B, Resta => '1', Res => B_neg);
    B_abs <= B when B(N-1) = '0' else B_neg;

    Zero_Check: process(B)
        variable is_zero : std_logic;
    begin
        is_zero := '1';
        for i in 0 to N-1 loop
            if B(i) = '1' then is_zero := '0'; end if;
        end loop;
        B_is_zero <= is_zero;
    end process;
    Err_Div_Cero <= B_is_zero;

    P(N) <= (others => '0');
    
    Gen_Etapas: for i in N-1 downto 0 generate
        signal S_i : std_logic_vector(N-1 downto 0);
        
        -- ¡CABLES SALVAVIDAS PARA LINUX!
        -- Esto evita los WARNINGS de la línea 89 y 90 que petan la memoria
        signal A_pad : std_logic_vector(N downto 0);
        signal B_pad : std_logic_vector(N downto 0);
    begin
        Valid_Shift: if N > 1 generate
            S_i <= P(i+1)(N-2 downto 0) & A_abs(i);
        end generate Valid_Shift;
        
        One_Bit: if N = 1 generate
            S_i(0) <= A_abs(i);
        end generate One_Bit;
        
        -- Asignamos las señales ANTES de meterlas en el bloque
        A_pad <= '0' & S_i;
        B_pad <= '0' & B_abs;

        -- Ahora Linux no se vuelve loco
        Restador_i: Sum_Res_Nb generic map(N => N+1)
            port map(
                A     => A_pad,
                B     => B_pad,
                Resta => '1',
                Res   => Sub_Res(i)
            );

        Q_interno(i) <= not Sub_Res(i)(N);
        P(i) <= Sub_Res(i)(N-1 downto 0) when Sub_Res(i)(N) = '0' else S_i;
    end generate Gen_Etapas;

    Comp2_Q: Sum_Res_Nb generic map(N => N) port map(A => ceros_N, B => Q_interno, Resta => '1', Res => Q_neg);
    
    Cociente <= (others => '0') when B_is_zero = '1' else
                Q_interno when signo_Q = '0' else Q_neg;
    Resto    <= (others => '0') when B_is_zero = '1' else P(0);

end Estructural_Puro;