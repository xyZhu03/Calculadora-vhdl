library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_ALU_Pantalla is
end tb_ALU_Pantalla;

architecture behavior of tb_ALU_Pantalla is

    -- 1. SEÑALES DE ENTRADA AL SISTEMA
    signal clk      : std_logic := '0';
    signal btnU     : std_logic := '0';
    signal btnC     : std_logic := '0';
    signal btnD     : std_logic := '0';
    signal sw       : std_logic_vector(7 downto 0) := (others => '0');

    -- 2. SEÑALES DE SALIDA Y ESPÍAS DE LA ALU
    signal led      : std_logic_vector(15 downto 0);
    signal disp_val : std_logic_vector(15 downto 0);
    signal dbg_reg_A, dbg_reg_B : signed(7 downto 0);
    signal dbg_reg_Op           : std_logic_vector(2 downto 0);
    signal fase_A, fase_Op, fase_B, fase_Res, error_math : std_logic;
    
    -- 3. SEÑALES INTERMEDIAS BCD -> FORMATEADOR
    signal signo : std_logic;
    signal millares, centenas, decenas, unidades : std_logic_vector(3 downto 0);

    -- 4. SEÑAL INTERMEDIA FORMATEADOR -> OLED (El bus de 64 caracteres)
    signal linea_lcd : std_logic_vector(511 downto 0);
    signal s_Res : signed(15 downto 0);
    
    -- 5. SALIDAS FÍSICAS DE LA OLED
    signal oled_cs, oled_sdin, oled_dc, oled_sclk, oled_res, oled_vccen, oled_pmoden : std_logic;

    constant clk_period : time := 10 ns;
    signal end_sim : boolean := false;

begin

    -- RELOJ
    clk_process :process
    begin
        while not end_sim loop clk <= '0'; wait for clk_period/2; clk <= '1'; wait for clk_period/2; end loop;
        wait;
    end process;

    -- INSTANCIA 1: LA ALU
    U_ALU: entity work.Calc_Fisica
        port map (
            clk => clk, btnU => btnU, btnC => btnC, btnD => btnD, sw => sw,
            led => led, disp_val => disp_val,
            dbg_reg_A => dbg_reg_A, dbg_reg_B => dbg_reg_B, dbg_reg_Op => dbg_reg_Op,
            fase_A => fase_A, fase_Op => fase_Op, fase_B => fase_B, fase_Res => fase_Res, error_math => error_math
        );

    s_Res <= signed(led);

    -- INSTANCIA 2: EL BIN2BCD (Necesario para el formateador)
    U_BCD: entity work.Bin2BCD
        port map (
            binario_in => disp_val, signo => signo,
            millares => millares, centenas => centenas, decenas => decenas, unidades => unidades
        );

    -- INSTANCIA 3: EL FORMATEADOR LCD (Mapeado exactamente a tus puertos)
    U_LCD: entity work.Formateador_LCD
        port map(
            clk => clk, A_val => dbg_reg_A, B_val => dbg_reg_B, Res_val => s_Res, Op_val => dbg_reg_Op,
            fase_A => fase_A, fase_Op => fase_Op, fase_B => fase_B, fase_Res => fase_Res, error_math => error_math, 
            millares => millares, centenas => centenas, decenas => decenas, unidades => unidades,
            linea_lcd => linea_lcd
        );

    -- INSTANCIA 4: EL DRIVER OLED
    U_OLED: entity work.Driver_OLED
        port map(
            clk => clk, linea_lcd => linea_lcd,
            oled_cs => oled_cs, oled_sdin => oled_sdin, oled_dc => oled_dc,
            oled_sclk => oled_sclk, oled_res => oled_res, oled_vccen => oled_vccen, oled_pmoden => oled_pmoden
        );

    -- ESTÍMULOS DE LA PRUEBA
    stim_proc: process
        procedure click(signal btn : out std_logic) is
        begin
            btn <= '1'; wait for 50 ns; btn <= '0'; wait for 50 ns; 
        end procedure;
    begin        
        wait for 100 ns;
        
        -- Reset manual inicial
        btnD <= '1'; wait for 200 ns; btnD <= '0'; wait for 200 ns;

        -- Como tienes tu Driver_OLED con "delay_cnt < 100", la inicialización es rapidísima.
        -- Con 50 microsegundos sobra para que la máquina de estados llegue a TURN_ON_DISPLAY
        wait for 50 us; 

        -- Metemos los datos: 12 + 5 = 17
        sw <= "00001100"; wait for 50 ns; click(btnU); -- A = 12
        sw <= "00000000"; wait for 50 ns; click(btnU); -- Op = '+' 
        sw <= "00000101"; wait for 50 ns; click(btnC); -- B = 5 -> CALCULAR
        
        -- Damos tiempo a la máquina SPI de la pantalla a enviar los píxeles
        wait for 500 us;

        end_sim <= true; 
        wait;
    end process;
end behavior;