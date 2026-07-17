library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Calculadora_Top is
    Port ( 
        clk         : in  STD_LOGIC;
        sw          : in  STD_LOGIC_VECTOR (7 downto 0);
        btnU        : in  STD_LOGIC; 
        btnC        : in  STD_LOGIC; 
        btnD        : in  STD_LOGIC; 
        filas       : in  STD_LOGIC_VECTOR (3 downto 0);
        columnas    : out STD_LOGIC_VECTOR (3 downto 0);
        led         : out STD_LOGIC_VECTOR (15 downto 0);
        seg         : out STD_LOGIC_VECTOR (6 downto 0);
        an          : out STD_LOGIC_VECTOR (3 downto 0);
        oled_cs     : out STD_LOGIC;
        oled_sdin   : out STD_LOGIC;
        oled_dc     : out STD_LOGIC;
        oled_sclk   : out STD_LOGIC;
        oled_res    : out STD_LOGIC;
        oled_vccen  : out STD_LOGIC;
        oled_pmoden : out STD_LOGIC
    );
end Calculadora_Top;

architecture Behavioral of Calculadora_Top is
    signal s_btnU_limpio, s_btnC_limpio, s_btnD_limpio : STD_LOGIC;
    signal s_btnU_reg, s_btnC_reg, s_btnD_reg : STD_LOGIC := '0';
    
    signal s_pulso_enter, s_pulso_reset : STD_LOGIC;
    signal s_tecla_detectada : STD_LOGIC_VECTOR(4 downto 0);
    signal s_tecla_pulsada, s_tecla_pulsada_limpia : STD_LOGIC;
    signal s_tecla_reg : STD_LOGIC := '0';
    signal s_pulso_teclado : STD_LOGIC;
    signal s_acumulador : STD_LOGIC_VECTOR(7 downto 0) := (others => '0');
    signal s_es_negativo : STD_LOGIC := '0';
    signal s_usando_teclado : STD_LOGIC := '0';
    signal s_limpiar_acumulador : STD_LOGIC := '0';
    
    signal s_tecla_enter_pulse, s_tecla_calc_pulse, s_tecla_reset_pulse : STD_LOGIC := '0';
    signal s_enter_final, s_calc_final, s_reset_final : STD_LOGIC;
    signal s_datos_entrada : STD_LOGIC_VECTOR(7 downto 0);

    signal s_disp_val : STD_LOGIC_VECTOR(15 downto 0);
    signal s_signo    : STD_LOGIC;
    signal s_millares, s_centenas, s_decenas, s_unidades : STD_LOGIC_VECTOR(3 downto 0);
    signal s_led_interno : STD_LOGIC_VECTOR(15 downto 0);
    signal s_A, s_B : signed(7 downto 0);
    signal s_Op     : std_logic_vector(2 downto 0);
    signal s_Res    : signed(15 downto 0);
    signal f_A, f_Op, f_B, f_Res : std_logic;
    signal s_error_math : std_logic; 
    signal s_linea_lcd : STD_LOGIC_VECTOR(511 downto 0);
    signal s_Ans_Reg : signed(15 downto 0) := (others => '0');
    signal f_Res_reg : std_logic := '0';

begin
    led <= s_led_interno;

    U1: entity work.Antirrebote generic map ( TIEMPO_ESPERA => 10 ) port map ( clk => clk, btn_in => btnU, btn_out => s_btnU_limpio );
    U2: entity work.Antirrebote generic map ( TIEMPO_ESPERA => 10 ) port map ( clk => clk, btn_in => btnC, btn_out => s_btnC_limpio );
    U_Anti_D: entity work.Antirrebote generic map ( TIEMPO_ESPERA => 10 ) port map ( clk => clk, btn_in => btnD, btn_out => s_btnD_limpio );
    U_Teclado: entity work.Escaner_Teclado port map ( clk => clk, filas => filas, columnas => columnas, tecla_detectada => s_tecla_detectada, pulsado => s_tecla_pulsada );
    U_Anti_Teclado: entity work.Antirrebote generic map ( TIEMPO_ESPERA => 10 ) port map ( clk => clk, btn_in => s_tecla_pulsada, btn_out => s_tecla_pulsada_limpia );
    
    process(clk)
    begin
        if rising_edge(clk) then
            s_btnU_reg <= s_btnU_limpio;
            s_btnC_reg <= s_btnC_limpio; 
            s_btnD_reg <= s_btnD_limpio;
            s_tecla_reg <= s_tecla_pulsada_limpia;
            f_Res_reg <= f_Res;
            
            if f_Res = '1' and f_Res_reg = '0' then
                s_Ans_Reg <= s_Res;
            end if;
        end if;
    end process;
    
    s_pulso_enter   <= s_btnU_limpio and not s_btnU_reg;
    s_pulso_reset   <= s_btnC_limpio and not s_btnC_reg;
    s_pulso_teclado <= s_tecla_pulsada_limpia and not s_tecla_reg;
    
    process(clk)
        variable v_temp : integer;
    begin
        if rising_edge(clk) then
            s_tecla_enter_pulse <= '0';
            s_tecla_calc_pulse <= '0'; 
            s_tecla_reset_pulse <= '0';
            
            if s_limpiar_acumulador = '1' then
                s_acumulador <= (others => '0');
                s_es_negativo <= '0'; 
                s_limpiar_acumulador <= '0';
            end if;

            if s_pulso_teclado = '1' then
                s_usando_teclado <= '1';
                
                -- Uso de comparacion estricta de binarios (evitamos errores del parser)
                if unsigned(s_tecla_detectada) <= to_unsigned(9, 5) then
                    if s_es_negativo = '1' then 
                        v_temp := to_integer(signed(s_acumulador)) * 10 - to_integer(unsigned(s_tecla_detectada));
                    else 
                        v_temp := to_integer(signed(s_acumulador)) * 10 + to_integer(unsigned(s_tecla_detectada)); 
                    end if;
                    
                    if v_temp > 127 then 
                        s_acumulador <= "01111111";
                    elsif v_temp < -128 then 
                        s_acumulador <= "10000000";
                    else 
                        s_acumulador <= std_logic_vector(to_signed(v_temp, 8)); 
                    end if;
                    
                elsif unsigned(s_tecla_detectada) = to_unsigned(10, 5) then 
                    s_tecla_enter_pulse <= '1'; 
                    s_limpiar_acumulador <= '1';
                    
                elsif unsigned(s_tecla_detectada) = to_unsigned(11, 5) then 
                    s_tecla_calc_pulse <= '1';
                    s_limpiar_acumulador <= '1'; 
                    
                elsif unsigned(s_tecla_detectada) = to_unsigned(12, 5) then 
                    s_tecla_reset_pulse <= '1'; 
                    s_limpiar_acumulador <= '1';
                    
                elsif unsigned(s_tecla_detectada) = to_unsigned(13, 5) then
                    v_temp := to_integer(signed(s_acumulador)) / 10;
                    s_acumulador <= std_logic_vector(to_signed(v_temp, 8));
                    if v_temp = 0 then 
                        s_es_negativo <= '0'; 
                    end if;
                    
                elsif unsigned(s_tecla_detectada) = to_unsigned(14, 5) then
                    if s_Ans_Reg > to_signed(127, 16) then 
                        s_acumulador <= "01111111";
                        s_es_negativo <= '0';
                    elsif s_Ans_Reg < to_signed(-128, 16) then 
                        s_acumulador <= "10000000"; 
                        s_es_negativo <= '1';
                    else 
                        s_acumulador <= std_logic_vector(resize(s_Ans_Reg, 8));
                        if s_Ans_Reg(15) = '1' then 
                            s_es_negativo <= '1'; 
                        else 
                            s_es_negativo <= '0'; 
                        end if;
                    end if;
                    
                elsif unsigned(s_tecla_detectada) = to_unsigned(15, 5) then
                    s_es_negativo <= not s_es_negativo;
                    s_acumulador <= std_logic_vector(-signed(s_acumulador));
                end if;
            end if;

            if s_pulso_enter = '1' or s_pulso_reset = '1' or s_btnD_limpio = '1' then
                s_limpiar_acumulador <= '1';
                s_usando_teclado <= '0'; 
            end if;
        end if;
    end process;

    s_enter_final <= s_pulso_enter or s_tecla_enter_pulse;
    s_calc_final  <= s_pulso_reset or s_tecla_calc_pulse;
    s_reset_final <= s_btnD_limpio or s_tecla_reset_pulse; 
    s_datos_entrada <= s_acumulador when s_usando_teclado = '1' else sw;
    
    U3: entity work.Calc_Fisica
        port map (
            clk => clk, btnU => s_enter_final, btnC => s_calc_final, btnD => s_reset_final, sw => s_datos_entrada,
            led => s_led_interno, disp_val => s_disp_val,
            dbg_reg_A => s_A, dbg_reg_B => s_B, dbg_reg_Op => s_Op,
            fase_A => f_A, fase_Op => f_Op, fase_B => f_B, fase_Res => f_Res, error_math => s_error_math
        );

    s_Res <= signed(s_led_interno);
    
    U4: entity work.Bin2BCD 
        port map (
            binario_in => s_disp_val, signo => s_signo, millares => s_millares, centenas => s_centenas, decenas => s_decenas, unidades => s_unidades
        );
        
    U_LCD: entity work.Formateador_LCD
        port map(
            clk => clk, A_val => s_A, B_val => s_B, Res_val => s_Res, Op_val => s_Op,
            fase_A => f_A, fase_Op => f_Op, fase_B => f_B, fase_Res => f_Res, error_math => s_error_math, 
            millares => s_millares, centenas => s_centenas, decenas => s_decenas, unidades => s_unidades,
            linea_lcd => s_linea_lcd
        );
        
    U_OLED: entity work.Driver_OLED
        port map( 
            clk => clk, linea_lcd => s_linea_lcd, oled_cs => oled_cs, oled_sdin => oled_sdin, 
            oled_dc => oled_dc, oled_sclk => oled_sclk, oled_res => oled_res, 
            oled_vccen => oled_vccen, oled_pmoden => oled_pmoden 
        );
        
    U5: entity work.Controlador_7Seg 
        port map (
            clk => clk, signo => s_signo, error_math => s_error_math, millares => s_millares, 
            centenas => s_centenas, decenas => s_decenas, unidades => s_unidades, seg => seg, an => an
        );

end Behavioral;