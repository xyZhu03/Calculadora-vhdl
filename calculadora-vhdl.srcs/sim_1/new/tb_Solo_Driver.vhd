library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_Solo_Driver is
end tb_Solo_Driver;

architecture behavior of tb_Solo_Driver is

    signal clk        : std_logic := '0';
    
    -- Bus de 512 bits que simula la salida del formateador
    signal linea_lcd  : std_logic_vector(511 downto 0) := (others => '0');
    
    -- Salidas físicas
    signal oled_cs, oled_sdin, oled_dc, oled_sclk, oled_res, oled_vccen, oled_pmoden : std_logic;

    constant clk_period : time := 10 ns;
    signal end_sim : boolean := false;

begin

    -- GENERADOR DE RELOJ (100 MHz)
    clk_process :process
    begin
        while not end_sim loop clk <= '0'; wait for clk_period/2; clk <= '1'; wait for clk_period/2; end loop;
        wait;
    end process;

    -- EL DRIVER AISLADO (Con su memoria de fuentes interna)
    U_DRIVER: entity work.Driver_OLED
        port map(
            clk => clk,
            linea_lcd => linea_lcd,
            oled_cs => oled_cs,
            oled_sdin => oled_sdin,
            oled_dc => oled_dc,
            oled_sclk => oled_sclk,
            oled_res => oled_res,
            oled_vccen => oled_vccen,
            oled_pmoden => oled_pmoden
        );

    -- PRUEBA DE FUNCIONAMIENTO
    stim_proc: process
    begin
        wait for 100 ns;

        -- Rellenamos la pantalla virtual con la letra 'A' (x"41" en Hexadecimal / ASCII)
        -- Así el driver tendrá algo que leer y enviar.
        for i in 0 to 63 loop
            linea_lcd( ((63-i)*8)+7 downto (63-i)*8 ) <= x"41";
        end loop;

        report "INICIANDO PRUEBA DEL DRIVER OLED AISLADO...";

        -- Como el delay_cnt de tu driver está bajado a 100 en el código que me pasaste,
        -- la secuencia de inicio será súper rápida. Con 2 milisegundos debería 
        -- inicializarse y empezar a mandar los píxeles por oled_sdin.
        wait for 2 ms;

        report "SIMULACION COMPLETADA";
        end_sim <= true;
        wait;
    end process;

end behavior;