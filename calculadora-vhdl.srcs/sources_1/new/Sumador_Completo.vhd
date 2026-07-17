library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Sumador_Completo is
    Port ( A    : in  STD_LOGIC;
           B    : in  STD_LOGIC;
           Cin  : in  STD_LOGIC;
           Sum  : out STD_LOGIC;
           Cout : out STD_LOGIC);
end Sumador_Completo;

architecture Puertas_Logicas of Sumador_Completo is
begin
    -- Matemáticas puras a nivel de transistor
    Sum  <= A xor B xor Cin;
    Cout <= (A and B) or (Cin and (A xor B));
end Puertas_Logicas;