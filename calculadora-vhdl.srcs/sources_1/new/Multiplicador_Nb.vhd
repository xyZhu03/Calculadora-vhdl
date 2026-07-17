library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Multiplicador_Nb is
    Generic ( N : integer := 5 );
    Port ( A   : in  STD_LOGIC_VECTOR (N-1 downto 0);
           B   : in  STD_LOGIC_VECTOR (N-1 downto 0);
           Res : out STD_LOGIC_VECTOR ((2*N)-1 downto 0));
end Multiplicador_Nb;

architecture Estructural_Puro of Multiplicador_Nb is

    -- ¡Reutilizamos tu Sumador paramétrico!
    component Sum_Res_Nb
        Generic ( N : integer );
        Port ( A, B : in STD_LOGIC_VECTOR (N-1 downto 0); Resta : in STD_LOGIC; Res : out STD_LOGIC_VECTOR (N-1 downto 0));
    end component;

    -- Matrices de cables para la estructura
    type matriz_2N is array (0 to N-1) of std_logic_vector((2*N)-1 downto 0);
    signal PP  : matriz_2N; -- Productos Parciales (Las puertas AND)
    signal Acc : matriz_2N; -- Acumuladores (Las salidas de los sumadores)

    -- Cables para signos y valores absolutos
    signal A_abs, B_abs, A_neg, B_neg : std_logic_vector(N-1 downto 0);
    signal Res_abs, Res_neg           : std_logic_vector((2*N)-1 downto 0);
    signal signo_final                : std_logic;

begin
    -- ==========================================
    -- FASE 1: VALORES ABSOLUTOS Y SIGNO (Estructural)
    -- ==========================================
    signo_final <= A(N-1) xor B(N-1); -- Puerta XOR física para el signo

    -- Calculamos el complemento a 2 de A (0 - A)
    Comp2_A: Sum_Res_Nb generic map(N => N) port map(A => (others=>'0'), B => A, Resta => '1', Res => A_neg);
    A_abs <= A when A(N-1) = '0' else A_neg; -- Multiplexor

    -- Calculamos el complemento a 2 de B (0 - B)
    Comp2_B: Sum_Res_Nb generic map(N => N) port map(A => (others=>'0'), B => B, Resta => '1', Res => B_neg);
    B_abs <= B when B(N-1) = '0' else B_neg; -- Multiplexor

    -- ==========================================
    -- FASE 2: MATRIZ DE PUERTAS AND (Productos Parciales)
    -- ==========================================
    Gen_Filas: for i in 0 to N-1 generate
        Gen_Columnas: for j in 0 to (2*N)-1 generate
            -- Si el bit está dentro del rango desplazado, ponemos la puerta AND
            Valid_Bit: if (j >= i) and (j < i+N) generate
                PP(i)(j) <= A_abs(j-i) and B_abs(i);
            end generate Valid_Bit;
            
            -- Si está fuera (relleno de ceros a izquierda y derecha), lo atamos a GND
            Zero_Bit: if (j < i) or (j >= i+N) generate
                PP(i)(j) <= '0';
            end generate Zero_Bit;
        end generate Gen_Columnas;
    end generate Gen_Filas;

    -- ==========================================
    -- FASE 3: ÁRBOL DE SUMADORES (Cascada)
    -- ==========================================
    Acc(0) <= PP(0); -- El primer producto parcial no se suma con nada
    
    Gen_Adders: for i in 1 to N-1 generate
        -- Instanciamos N-1 sumadores de tamaño doble (2*N)
        Adder_i: Sum_Res_Nb generic map(N => 2*N) 
            port map(A => Acc(i-1), B => PP(i), Resta => '0', Res => Acc(i));
    end generate Gen_Adders;

    Res_abs <= Acc(N-1); -- El resultado final positivo

    -- ==========================================
    -- FASE 4: RESTAURAR EL SIGNO FINAL
    -- ==========================================
    -- Calculamos el complemento a 2 del resultado final (0 - Res_abs)
    Comp2_Res: Sum_Res_Nb generic map(N => 2*N) port map(A => (others=>'0'), B => Res_abs, Resta => '1', Res => Res_neg);
    
    -- Multiplexor final
    Res <= Res_abs when signo_final = '0' else Res_neg;

end Estructural_Puro;