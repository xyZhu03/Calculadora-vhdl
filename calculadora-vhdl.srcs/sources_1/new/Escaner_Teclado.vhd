library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Escaner_Teclado is
    Port ( 
        clk             : in  STD_LOGIC;
        filas           : in  STD_LOGIC_VECTOR (3 downto 0);
        columnas        : out STD_LOGIC_VECTOR (3 downto 0);
        tecla_detectada : out STD_LOGIC_VECTOR (4 downto 0);
        pulsado         : out STD_LOGIC
    );
end Escaner_Teclado;

architecture Behavioral of Escaner_Teclado is
    -- ¡LIBERADO! Entero puro sin límite
    signal cont_reloj : integer := 0;
    signal estado_columna : integer range 0 to 3 := 0;
begin
    process(clk)
    begin
        if rising_edge(clk) then
            cont_reloj <= cont_reloj + 1;

            if cont_reloj = 0 then
                case estado_columna is
                    when 0 => columnas <= "0111"; 
                    when 1 => columnas <= "1011"; 
                    when 2 => columnas <= "1101"; 
                    when 3 => columnas <= "1110"; 
                    when others => columnas <= "1111";
                end case;
            end if;

            -- ¡Acelerado a 9 ciclos garantizando seguridad extrema!
            if cont_reloj >= 9 then
                cont_reloj <= 0;
                
                if filas = "1111" then
                    pulsado <= '0';
                    if estado_columna = 3 then estado_columna <= 0;
                    else estado_columna <= estado_columna + 1; end if;
                else
                    pulsado <= '1';
                    if estado_columna = 0 then
                        if filas(3) = '0' then tecla_detectada <= "00001"; end if;
                        if filas(2) = '0' then tecla_detectada <= "00100"; end if;
                        if filas(1) = '0' then tecla_detectada <= "00111"; end if;
                        if filas(0) = '0' then tecla_detectada <= "00000"; end if;
                    elsif estado_columna = 1 then
                        if filas(3) = '0' then tecla_detectada <= "00010"; end if;
                        if filas(2) = '0' then tecla_detectada <= "00101"; end if;
                        if filas(1) = '0' then tecla_detectada <= "01000"; end if;
                        if filas(0) = '0' then tecla_detectada <= "01111"; end if;
                    elsif estado_columna = 2 then
                        if filas(3) = '0' then tecla_detectada <= "00011"; end if;
                        if filas(2) = '0' then tecla_detectada <= "00110"; end if;
                        if filas(1) = '0' then tecla_detectada <= "01001"; end if;
                        if filas(0) = '0' then tecla_detectada <= "01110"; end if;
                    elsif estado_columna = 3 then
                        if filas(3) = '0' then tecla_detectada <= "01010"; end if;
                        if filas(2) = '0' then tecla_detectada <= "01011"; end if;
                        if filas(1) = '0' then tecla_detectada <= "01100"; end if;
                        if filas(0) = '0' then tecla_detectada <= "01101"; end if;
                    end if;
                end if;
            end if;
        end if;
    end process;
end Behavioral;