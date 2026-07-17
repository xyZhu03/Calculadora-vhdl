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
        variable int_A   : integer;
    begin
        if rising_edge(clk) then
            -- 1. LIMPIAR PANTALLA
            v_linea := (others => x"20");

            -- Mantenemos lo del nivel 1 que sabíamos que funcionaba
            case Op_val is
                when "000" => v_linea(31) := x"2B"; 
                when "001" => v_linea(31) := x"2D"; 
                when others => v_linea(31) := x"3F"; 
            end case;

            v_linea(59) := std_logic_vector(resize(unsigned(millares), 8) + 48);
            v_linea(60) := std_logic_vector(resize(unsigned(centenas), 8) + 48);
            v_linea(61) := std_logic_vector(resize(unsigned(decenas), 8) + 48);
            v_linea(62) := std_logic_vector(resize(unsigned(unidades), 8) + 48);

            -- ==========================================
            -- NUEVO NIVEL 2: PRUEBA DE TIPO 'SIGNED'
            -- ==========================================
            
            -- ¿Soporta Linux comparar un signed con 'U' contra el cero?
            if A_val < 0 then 
                v_linea(12) := x"2D"; -- Ponemos un '-'
            end if;

            -- ¿Soporta Linux convertir un signed con 'U' a integer?
            int_A := to_integer(A_val);

            -- Usamos la variable para que el compilador no la borre por optimización
            if int_A = 12 then
                v_linea(13) := x"41"; -- Ponemos una 'A' si lee bien el 12 de tu testbench
            end if;

            -- 4. VOLCADO AL BUS
            for i in 0 to 63 loop
                linea_lcd( ((63-i)*8)+7 downto (63-i)*8 ) <= v_linea(i);
            end loop;
        end if;
    end process;
end Behavioral;