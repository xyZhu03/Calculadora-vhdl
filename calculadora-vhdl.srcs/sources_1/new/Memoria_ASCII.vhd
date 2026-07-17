library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Memoria_ASCII is
    Port (
        clk        : in  STD_LOGIC;
        ascii_in   : in  STD_LOGIC_VECTOR(7 downto 0);
        fila_y     : in  integer range 0 to 7;
        pixel_fila : out STD_LOGIC_VECTOR(5 downto 0) 
    );
end Memoria_ASCII;

architecture ROM of Memoria_ASCII is
    type rom_type is array (0 to 7) of std_logic_vector(5 downto 0);
    
    constant CHAR_SPACE : rom_type := ("000000", "000000", "000000", "000000", "000000", "000000", "000000", "000000");
    constant CHAR_0 : rom_type := ("011100", "100010", "100010", "100010", "100010", "100010", "011100", "000000");
    constant CHAR_1 : rom_type := ("001000", "011000", "101000", "001000", "001000", "001000", "111110", "000000");
    constant CHAR_2 : rom_type := ("011100", "100010", "000010", "001100", "010000", "100000", "111110", "000000");
    constant CHAR_3 : rom_type := ("011100", "100010", "000100", "000100", "000010", "100010", "011100", "000000");
    constant CHAR_4 : rom_type := ("000110", "001010", "010010", "100010", "111110", "000010", "000010", "000000");
    constant CHAR_5 : rom_type := ("111110", "100000", "111100", "000010", "000010", "100010", "011100", "000000");
    constant CHAR_6 : rom_type := ("011100", "100000", "111100", "100010", "100010", "100010", "011100", "000000");
    constant CHAR_7 : rom_type := ("111110", "000010", "000100", "001000", "010000", "010000", "010000", "000000");
    constant CHAR_8 : rom_type := ("011100", "100010", "100010", "011100", "100010", "100010", "011100", "000000");
    constant CHAR_9 : rom_type := ("011100", "100010", "100010", "100010", "011110", "000010", "011100", "000000");
    
    constant CHAR_E : rom_type := ("111110", "100000", "111100", "100000", "100000", "100000", "111110", "000000");
    constant CHAR_R : rom_type := ("111100", "100010", "100010", "111100", "101000", "100100", "100010", "000000");
    constant CHAR_O : rom_type := ("011100", "100010", "100010", "100010", "100010", "100010", "011100", "000000");

    constant CHAR_PLUS  : rom_type := ("000000", "001000", "001000", "111110", "001000", "001000", "000000", "000000");
    constant CHAR_MINUS : rom_type := ("000000", "000000", "000000", "111110", "000000", "000000", "000000", "000000");
    constant CHAR_MULT  : rom_type := ("000000", "100010", "010100", "001000", "010100", "100010", "000000", "000000");
    constant CHAR_DIV   : rom_type := ("000000", "000010", "000100", "001000", "010000", "100000", "000000", "000000");
    constant CHAR_EQUAL : rom_type := ("000000", "000000", "111110", "000000", "111110", "000000", "000000", "000000");
    constant CHAR_POWER : rom_type := ("000000", "010000", "001000", "000100", "001000", "010000", "000000", "000000");
    constant CHAR_MOD   : rom_type := ("110010", "110100", "001000", "010000", "001011", "010011", "000000", "000000");
begin
    process(clk)
    begin
        if rising_edge(clk) then
            case ascii_in is
                when x"30" => pixel_fila <= CHAR_0(fila_y);
                when x"31" => pixel_fila <= CHAR_1(fila_y);
                when x"32" => pixel_fila <= CHAR_2(fila_y);
                when x"33" => pixel_fila <= CHAR_3(fila_y);
                when x"34" => pixel_fila <= CHAR_4(fila_y);
                when x"35" => pixel_fila <= CHAR_5(fila_y);
                when x"36" => pixel_fila <= CHAR_6(fila_y);
                when x"37" => pixel_fila <= CHAR_7(fila_y);
                when x"38" => pixel_fila <= CHAR_8(fila_y);
                when x"39" => pixel_fila <= CHAR_9(fila_y);
                when x"2B" => pixel_fila <= CHAR_PLUS(fila_y);
                when x"2D" => pixel_fila <= CHAR_MINUS(fila_y);
                when x"2A" => pixel_fila <= CHAR_MULT(fila_y);
                when x"2F" => pixel_fila <= CHAR_DIV(fila_y);
                when x"3D" => pixel_fila <= CHAR_EQUAL(fila_y);
                when x"45" => pixel_fila <= CHAR_E(fila_y);
                when x"52" => pixel_fila <= CHAR_R(fila_y);
                when x"4F" => pixel_fila <= CHAR_O(fila_y);
                when x"5E" => pixel_fila <= CHAR_POWER(fila_y);
                when x"25" => pixel_fila <= CHAR_MOD(fila_y); 
                when others => pixel_fila <= CHAR_SPACE(fila_y);
            end case;
        end if;
    end process;
end ROM;