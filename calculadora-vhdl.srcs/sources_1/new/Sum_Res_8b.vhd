library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Sum_Res_Nb is
    Generic ( N : integer := 8 ); -- ¡El parámetro mágico!
    Port ( A     : in  STD_LOGIC_VECTOR (N-1 downto 0);
           B     : in  STD_LOGIC_VECTOR (N-1 downto 0);
           Resta : in  STD_LOGIC; -- 0 para Suma, 1 para Resta
           Res   : out STD_LOGIC_VECTOR (N-1 downto 0));
end Sum_Res_Nb;

architecture Estructural_Parametrizable of Sum_Res_Nb is
    -- Declaramos que vamos a usar nuestro "ladrillo"
    component Sumador_Completo
        Port ( A, B, Cin : in STD_LOGIC;
               Sum, Cout : out STD_LOGIC);
    end component;

    -- Cables internos dependientes de N
    signal Cable_Carry : STD_LOGIC_VECTOR (N downto 0); -- Necesita un bit más que N para el acarreo final
    signal B_Modificado: STD_LOGIC_VECTOR (N-1 downto 0);

begin
    -- El acarreo inicial es 0 si sumamos, y 1 si restamos (parte del complemento a 2)
    Cable_Carry(0) <= Resta;

    -- Generamos N sumadores en cadena (Ripple Carry Adder)
    Gen_Sumadores: for i in 0 to N-1 generate
    begin
        -- Si Resta=1, invierte B (XOR actúa como inversor controlado)
        B_Modificado(i) <= B(i) xor Resta;
        
        -- Soldamos los cables al Sumador Completo
        FA: Sumador_Completo port map (
            A    => A(i),
            B    => B_Modificado(i),
            Cin  => Cable_Carry(i),
            Sum  => Res(i),
            Cout => Cable_Carry(i+1)
        );
    end generate;

end Estructural_Parametrizable;