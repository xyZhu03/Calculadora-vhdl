library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_Calc_Fisica is
end tb_Calc_Fisica;

architecture behavior of tb_Calc_Fisica is

    component Calc_Fisica
    Port ( clk  : in  STD_LOGIC;
           btnU : in  STD_LOGIC;
           btnC : in  STD_LOGIC;
           btnD : in  STD_LOGIC;
           sw   : in  STD_LOGIC_VECTOR (4 downto 0);
           led  : out STD_LOGIC_VECTOR (15 downto 0));
    end component;

    -- Señales de estímulo
    signal clk  : std_logic := '0';
    signal btnU : std_logic := '0';
    signal btnC : std_logic := '0';
    signal btnD : std_logic := '0';
    signal sw   : std_logic_vector(4 downto 0) := (others => '0');
    signal led  : std_logic_vector(15 downto 0);

    constant clk_period : time := 10 ns;

begin
    uut: Calc_Fisica PORT MAP (clk=>clk, btnU=>btnU, btnC=>btnC, btnD=>btnD, sw=>sw, led=>led);

    -- Generador de reloj
    clk_process :process
    begin
        clk <= '0'; wait for clk_period/2;
        clk <= '1'; wait for clk_period/2;
    end process;

    -- Proceso de prueba: Simular una operación completa (7 * 3)
    stim_proc: process
    begin		
        -- 1. Reset inicial
        btnD <= '1'; wait for 40 ns; btnD <= '0'; wait for 40 ns;

        -- 2. Introducir Operando A = 7 ("00111")
        sw <= "00111"; 
        wait for 20 ns;
        btnU <= '1'; wait for 40 ns; btnU <= '0'; -- Pulsar y soltar Enter
        wait for 100 ns;

        -- 3. Introducir Operación = Multiplicación (2 en binario: "00010")
        -- Usamos los switches para elegir el operador (10 es el bit 1 de reg_Op)
        sw <= "00010"; 
        wait for 20 ns;
        btnU <= '1'; wait for 40 ns; btnU <= '0'; -- Pulsar y soltar Enter
        wait for 100 ns;

        -- 4. Introducir Operando B = 3 ("00011") y Calcular
        sw <= "00011"; 
        wait for 20 ns;
        btnC <= '1'; wait for 40 ns; btnC <= '0'; -- Pulsar "="
        
        -- Aquí el resultado en led(7:0) debería ser 21 (15 en hex)
        wait for 200 ns;
        
        -- 5. Probar el Reset (Limpiar pantalla)
        btnD <= '1'; wait for 40 ns; btnD <= '0';

        wait;
    end process;

end behavior;