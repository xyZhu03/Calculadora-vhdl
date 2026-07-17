library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Formateador_LCD is
    Port ( 
        clk        : in STD_LOGIC;
        A_val      : in signed(7 downto 0);
        B_val      : in signed(7 downto 0);
        Res_val    : in signed(15 downto 0);
        Op_val     : in std_logic_vector(2 downto 0); 
        fase_A     : in std_logic;
        fase_Op    : in std_logic;
        fase_B     : in std_logic;
        fase_Res   : in std_logic;
        error_math : in std_logic;
        millares   : in STD_LOGIC_VECTOR(3 downto 0);
        centenas   : in STD_LOGIC_VECTOR(3 downto 0);
        decenas    : in STD_LOGIC_VECTOR(3 downto 0);
        unidades   : in STD_LOGIC_VECTOR(3 downto 0);
        linea_lcd  : out STD_LOGIC_VECTOR(511 downto 0) 
    );
end Formateador_LCD;

architecture Behavioral of Formateador_LCD is
    type char_array is array (0 to 63) of std_logic_vector(7 downto 0);
begin
    process(clk)
        variable v_linea : char_array;
        variable abs_A   : integer;
        variable abs_B   : integer;
    begin
        if rising_edge(clk) then
            v_linea := (others => x"20");

            case Op_val is
                when "000" => v_linea(31) := x"2B"; 
                when "001" => v_linea(31) := x"2D"; 
                when "010" => v_linea(31) := x"2A"; 
                when "011" => v_linea(31) := x"5E"; 
                when "100" => v_linea(31) := x"2F"; 
                when "101" => v_linea(31) := x"25"; 
                when others => v_linea(31) := x"20";
            end case;

            v_linea(59) := std_logic_vector(resize(unsigned(millares), 8) + 48);
            v_linea(60) := std_logic_vector(resize(unsigned(centenas), 8) + 48);
            v_linea(61) := std_logic_vector(resize(unsigned(decenas), 8) + 48);
            v_linea(62) := std_logic_vector(resize(unsigned(unidades), 8) + 48);

            if A_val < 0 then 
                v_linea(12) := x"2D"; 
            end if;
            abs_A := abs(to_integer(A_val));
            v_linea(13) := std_logic_vector(to_unsigned(48 + (abs_A / 100), 8));
            v_linea(14) := std_logic_vector(to_unsigned(48 + ((abs_A / 10) mod 10), 8));
            v_linea(15) := std_logic_vector(to_unsigned(48 + (abs_A mod 10), 8));

            if B_val < 0 then 
                v_linea(44) := x"2D"; 
            end if;
            abs_B := abs(to_integer(B_val));
            v_linea(45) := std_logic_vector(to_unsigned(48 + (abs_B / 100), 8));
            v_linea(46) := std_logic_vector(to_unsigned(48 + ((abs_B / 10) mod 10), 8));
            v_linea(47) := std_logic_vector(to_unsigned(48 + (abs_B mod 10), 8));

            v_linea(56) := x"3D"; 
            v_linea(57) := x"20"; 
            if Res_val < 0 then 
                v_linea(57) := x"2D"; 
            end if;

            if fase_A = '1' then 
                v_linea(16 to 63) := (others => x"20");
            elsif fase_Op = '1' then 
                v_linea(32 to 63) := (others => x"20");
            elsif fase_B = '1' then 
                v_linea(48 to 63) := (others => x"20");
            end if;

            if error_math = '1' then
                v_linea(48 to 63) := (others => x"20");
                v_linea(55) := x"45"; v_linea(56) := x"52"; v_linea(57) := x"52"; 
                v_linea(58) := x"4F"; v_linea(59) := x"52";
            end if;

            for i in 0 to 63 loop
                linea_lcd( ((63-i)*8)+7 downto (63-i)*8 ) <= v_linea(i);
            end loop;
        end if;
    end process;
end Behavioral;