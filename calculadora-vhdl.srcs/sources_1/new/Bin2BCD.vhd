library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Bin2BCD is
    Port (
        binario_in : in  STD_LOGIC_VECTOR (15 downto 0);
        signo      : out STD_LOGIC;
        millares   : out STD_LOGIC_VECTOR (3 downto 0); 
        centenas   : out STD_LOGIC_VECTOR (3 downto 0); 
        decenas    : out STD_LOGIC_VECTOR (3 downto 0);
        unidades   : out STD_LOGIC_VECTOR (3 downto 0)
    );
end Bin2BCD;

architecture Behavioral of Bin2BCD is
begin
    process(binario_in)
        variable num_sig : signed(15 downto 0);
        variable temp    : integer; 
        variable m, c, d, u : integer;
    begin
        -- Inicialización segura
        num_sig := signed(binario_in);
        
        -- Signo
        if num_sig < 0 then
            signo <= '1';
            if num_sig = -32768 then temp := 32768;
            else temp := to_integer(-num_sig); end if;
        else
            signo <= '0';
            temp := to_integer(num_sig);
        end if;
        
        -- Saturación
        if temp > 9999 then temp := 9999; end if;
        
        m := 0; c := 0; d := 0; u := 0;

        -- Restas sucesivas en formato plano (Sintetizable y seguro)
        -- Millares
        while temp >= 1000 loop
            temp := temp - 1000;
            m := m + 1;
            exit when m = 9; -- Límite de seguridad para el sintetizador
        end loop;

        -- Centenas
        while temp >= 100 loop
            temp := temp - 100;
            c := c + 1;
            exit when c = 9;
        end loop;

        -- Decenas
        while temp >= 10 loop
            temp := temp - 10;
            d := d + 1;
            exit when d = 9;
        end loop;

        u := temp;
        
        -- Salidas
        millares <= std_logic_vector(to_unsigned(m, 4));
        centenas <= std_logic_vector(to_unsigned(c, 4));
        decenas  <= std_logic_vector(to_unsigned(d, 4));
        unidades <= std_logic_vector(to_unsigned(u, 4));
    end process;
end Behavioral;