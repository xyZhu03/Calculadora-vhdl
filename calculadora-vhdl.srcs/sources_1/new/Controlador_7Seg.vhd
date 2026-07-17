library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Controlador_7Seg is
    Port (
        clk        : in  STD_LOGIC;
        signo      : in  STD_LOGIC;
        error_math : in  STD_LOGIC;
        millares   : in  STD_LOGIC_VECTOR (3 downto 0);
        centenas   : in  STD_LOGIC_VECTOR (3 downto 0);
        decenas    : in  STD_LOGIC_VECTOR (3 downto 0);
        unidades   : in  STD_LOGIC_VECTOR (3 downto 0);
        seg        : out STD_LOGIC_VECTOR (6 downto 0);
        an         : out STD_LOGIC_VECTOR (3 downto 0)
    );
end Controlador_7Seg;

architecture Behavioral of Controlador_7Seg is
    signal refresco : unsigned(19 downto 0) := (others => '0');
    signal sel      : std_logic_vector(1 downto 0);
    signal bcd_in   : std_logic_vector(3 downto 0);
begin
    -- Divisor de reloj físico para el refresco del display (~95 Hz por dígito)
    process(clk)
    begin
        if rising_edge(clk) then
            refresco <= refresco + 1;
        end if;
    end process;

    sel <= std_logic_vector(refresco(19 downto 18));
    
    -- Multiplexor de Ánodos y Selección de Datos
    process(sel, signo, millares, centenas, decenas, unidades, error_math)
    begin
        if error_math = '1' then
            -- Muestra "Err " en el display (Error matemático)
            case sel is
                when "00" => an <= "1110"; bcd_in <= "1111"; -- AN0 (Derecha): Apagado
                when "01" => an <= "1101"; bcd_in <= "1101"; -- AN1: Letra 'r'
                when "10" => an <= "1011"; bcd_in <= "1101"; -- AN2: Letra 'r'
                when "11" => an <= "0111"; bcd_in <= "1110"; -- AN3 (Izquierda): Letra 'E'
                when others => an <= "1111"; bcd_in <= "1111";
            end case;
        else
            -- Funcionamiento normal (Números)
            case sel is
                when "00" => an <= "1110"; bcd_in <= unidades; 
                when "01" => an <= "1101"; bcd_in <= decenas;  
                when "10" => an <= "1011"; bcd_in <= centenas; 
                when "11" => 
                    an <= "0111";
                    if signo = '1' then 
                        bcd_in <= "1010"; -- Mostrar Signo '-'
                    elsif millares /= "0000" then 
                        bcd_in <= millares; -- Mostrar millares si >= 1000
                    else 
                        bcd_in <= "1111"; -- Apagado (Ocultar cero a la izquierda)
                    end if;
                when others => an <= "1111"; bcd_in <= "1111";
            end case;
        end if;
    end process;

    -- Decodificador BCD a 7 Segmentos (Lógica Activa Baja para Basys 3)
    process(bcd_in)
    begin
        case bcd_in is
            when "0000" => seg <= "1000000"; -- 0
            when "0001" => seg <= "1111001"; -- 1
            when "0010" => seg <= "0100100"; -- 2
            when "0011" => seg <= "0110000"; -- 3
            when "0100" => seg <= "0011001"; -- 4
            when "0101" => seg <= "0010010"; -- 5
            when "0110" => seg <= "0000010"; -- 6
            when "0111" => seg <= "1111000"; -- 7
            when "1000" => seg <= "0000000"; -- 8
            when "1001" => seg <= "0010000"; -- 9
            when "1010" => seg <= "0111111"; -- Signo '-'
            when "1101" => seg <= "0101111"; -- Letra 'r' minúscula
            when "1110" => seg <= "0000110"; -- Letra 'E' mayúscula
            when others => seg <= "1111111"; -- Apagado (1111)
        end case;
    end process;
end Behavioral;