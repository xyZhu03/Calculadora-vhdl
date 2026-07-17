library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_Calculadora_Top is
end tb_Calculadora_Top;

architecture behavior of tb_Calculadora_Top is

    -- Señales de entrada
    signal clk         : std_logic := '0';
    signal sw          : std_logic_vector(7 downto 0) := (others => '0');
    signal btnU        : std_logic := '0';
    signal btnC        : std_logic := '0';
    signal btnD        : std_logic := '0';
    signal filas       : std_logic_vector(3 downto 0) := "1111";

    -- Señales de salida
    signal columnas    : std_logic_vector(3 downto 0);
    signal led         : std_logic_vector(15 downto 0);
    signal seg         : std_logic_vector(6 downto 0);
    signal an          : std_logic_vector(3 downto 0);
    signal oled_cs, oled_sdin, oled_dc, oled_sclk, oled_res, oled_vccen, oled_pmoden : std_logic;

    -- Reloj de 100MHz
    constant clk_period : time := 10 ns;
    signal end_sim : boolean := false;

    -- Señales internas para emular la pulsación física en la matriz del teclado
    -- (Cruzamos filas y columnas según qué tecla queramos simular)
    signal pulsar_tecla_1 : std_logic := '0'; -- Tecla '1' (Fila 3, Col 3 en tu lógica)
    signal pulsar_tecla_B : std_logic := '1'; -- Tecla 'B' (Calcular)

begin

    -- Instancia del Sistema Completo
    uut: entity work.Calculadora_Top 
    PORT MAP (
        clk => clk, sw => sw, btnU => btnU, btnC => btnC, btnD => btnD,
        filas => filas, columnas => columnas,
        led => led, seg => seg, an => an,
        oled_cs => oled_cs, oled_sdin => oled_sdin, oled_dc => oled_dc,
        oled_sclk => oled_sclk, oled_res => oled_res, 
        oled_vccen => oled_vccen, oled_pmoden => oled_pmoden
    );

    -- Generador de Reloj
    clk_process : process
    begin
        while not end_sim loop
            clk <= '0'; wait for clk_period/2;
            clk <= '1'; wait for clk_period/2;
        end loop;
        wait;
    end process;

    -- Lógica de emulación física del Teclado Matricial
    -- Esto "puentea" la columna que está escaneando el sistema hacia la fila
    process(columnas, pulsar_tecla_1, pulsar_tecla_B)
    begin
        filas <= "1111"; -- Pull-ups activos (reposo)
        
        -- Si queremos pulsar '1' (Fila 3, Columna 0 según Escaner_Teclado estándar)
        -- Ajusta los índices según tu mapa de teclas si es necesario
        if pulsar_tecla_1 = '1' then filas(3) <= columnas(3); end if;
        
        -- Si queremos pulsar 'B' (Fila 3, Columna 1)
        if pulsar_tecla_B = '1' then filas(2) <= columnas(1); end if;
    end process;

    -- Proceso de estímulos
    stim_proc: process
        -- Procedimiento para pulsar un botón físico de la placa (venciendo el antirrebote)
        procedure click_placa(signal btn : out std_logic) is
        begin
            btn <= '1'; wait for 2 ms; -- Mantener 2ms (Antirrebote es 1ms)
            btn <= '0'; wait for 2 ms;
        end procedure;

        -- Procedimiento para pulsar una tecla del teclado matricial
        procedure click_teclado(signal tecla : out std_logic) is
        begin
            tecla <= '1'; wait for 3 ms; -- Tiempo para que el escáner y antirrebote lo vean
            tecla <= '0'; wait for 3 ms;
        end procedure;

    begin        
        -- 1. Reset inicial
        wait for 100 ns;
        click_placa(btnD);
        wait for 5 ms; -- Esperar a que la OLED y el sistema se estabilicen

        -- 2. OPERACIÓN CON SWITCHES Y BOTONES: 10 + 5
        report "Iniciando prueba: 10 + 5 con switches";
        sw <= std_logic_vector(to_unsigned(10, 8)); wait for 1 ms;
        click_placa(btnU); -- Cargar A=10
        
        sw <= std_logic_vector(to_unsigned(0, 8)); wait for 1 ms;
        click_placa(btnU); -- Cargar Op = '+'
        
        sw <= std_logic_vector(to_unsigned(5, 8)); wait for 1 ms;
        click_placa(btnC); -- Calcular -> Resultado 15
        
        wait for 10 ms; -- Ver cómo se actualiza la OLED y los 7-Seg

        -- 3. OPERACIÓN CON TECLADO MATRICIAL (Simulando pulsaciones)
        report "Iniciando prueba: Pulsar tecla 1 en el teclado matricial";
        click_teclado(pulsar_tecla_1);
        
        wait for 5 ms;
        
        -- 4. Finalizar
        report "Simulación de todas las interfaces completada";
        end_sim <= true;
        wait;
    end process;

end behavior;