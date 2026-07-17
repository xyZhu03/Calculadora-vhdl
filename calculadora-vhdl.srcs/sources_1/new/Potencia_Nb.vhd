library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Potencia_Nb is
    Port ( 
        A   : in  STD_LOGIC_VECTOR (7 downto 0);
        B   : in  STD_LOGIC_VECTOR (7 downto 0);
        Res : out STD_LOGIC_VECTOR (15 downto 0)
    );
end Potencia_Nb;

architecture Combinacional_Limitada of Potencia_Nb is
begin
    process(A, B)
        variable v_A : integer;
        variable v_B : integer;
        variable v_Res : integer;
    begin
        v_A := to_integer(signed(A));
        v_B := to_integer(signed(B));
        
        -- Para proteger la FPGA, limitamos combinacionalmente el exponente
        if v_B = 0 then
            v_Res := 1;
        elsif v_B = 1 then
            v_Res := v_A;
        elsif v_B = 2 then
            v_Res := v_A * v_A;
        elsif v_B = 3 then
            v_Res := v_A * v_A * v_A;
        else
            -- Si ponen un exponente > 3 o negativo, lo capamos a 0
            v_Res := 0; 
        end if;
        
        -- Control de límites para que no desborde en 16 bits (-32768 a +32767)
        if v_Res > 32767 then
            Res <= std_logic_vector(to_signed(32767, 16));
        elsif v_Res < -32768 then
            Res <= std_logic_vector(to_signed(-32768, 16));
        else
            Res <= std_logic_vector(to_signed(v_Res, 16));
        end if;
    end process;
end Combinacional_Limitada;