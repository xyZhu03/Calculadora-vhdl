library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Driver_OLED is
    Port (
        clk        : in  STD_LOGIC;
        linea_lcd  : in  STD_LOGIC_VECTOR(511 downto 0);
        oled_cs    : out STD_LOGIC;
        oled_sdin  : out STD_LOGIC;
        oled_dc    : out STD_LOGIC;
        oled_sclk  : out STD_LOGIC;
        oled_res   : out STD_LOGIC;
        oled_vccen : out STD_LOGIC;
        oled_pmoden: out STD_LOGIC
    );
end Driver_OLED;

architecture Behavioral of Driver_OLED is

    signal ascii_actual : std_logic_vector(7 downto 0);
    
    signal fila_y       : integer range 0 to 7 := 0;
    signal col_x        : integer range 0 to 5 := 5;
    signal pixel_fila   : std_logic_vector(5 downto 0);

    type state_type is (POWER_ON, DO_RESET, INIT_OLED, CLEAR_OLED, WAIT_VCCEN, TURN_ON_DISPLAY, 
                        CMD_15, CMD_C_S, CMD_C_E, CMD_75, CMD_R_S, CMD_R_E, 
                        FETCH_CHAR, FETCH_ROW, SEND_PIXEL_H, SEND_PIXEL_L, NEXT_PIXEL, SEND_SPI);
    signal state : state_type := POWER_ON;
    signal return_state : state_type := POWER_ON;
    
    signal clk_div      : unsigned(15 downto 0) := (others => '0');
    signal spi_clk_en   : std_logic := '0';
    
    -- El contador ahora nos servirá para contar milisegundos enteros
    signal delay_cnt    : unsigned(23 downto 0) := (others => '0');
    
    signal spi_data     : std_logic_vector(7 downto 0) := (others => '0');
    signal spi_bit_cnt  : integer range 0 to 7 := 7; 
    signal spi_busy     : std_logic := '0';
    signal spi_start    : std_logic := '0';
    signal is_command   : std_logic := '1';
    signal s_sclk_reg   : std_logic := '0';

    type init_rom_type is array (0 to 31) of std_logic_vector(7 downto 0);
    constant INIT_CMDS : init_rom_type := (
        x"AE", x"A0", x"72", x"A1", x"00", x"A2", x"00", x"A4", 
        x"A8", x"3F", x"AD", x"8E", x"B0", x"0B", x"B1", x"31", 
        x"B3", x"F0", x"8A", x"64", x"8B", x"78", x"8C", x"64", 
        x"BB", x"3A", x"BE", x"3E", x"87", x"06", x"81", x"91"
    );
    signal init_idx : integer range 0 to 32 := 0; 

    -- Comando SSD1331 para limpiar toda la pantalla: 0x25, Col Inicio (0), Fila Inicio (0), Col Fin (95), Fila Fin (63)
    type clear_rom_type is array (0 to 4) of std_logic_vector(7 downto 0);
    constant CLEAR_CMDS : clear_rom_type := (x"25", x"00", x"00", x"5F", x"3F");
    signal clr_idx : integer range 0 to 5 := 0;
    
    signal char_idx : integer range 0 to 63 := 0; 

begin
    oled_sclk <= s_sclk_reg;

    Font_ROM: entity work.Memoria_ASCII
        port map (clk => clk, ascii_in => ascii_actual, fila_y => fila_y, pixel_fila => pixel_fila);
        
    process(clk)
    begin
        if rising_edge(clk) then
            clk_div <= clk_div + 1;
            if clk_div(3) = '1' then 
                spi_clk_en <= '1';
                clk_div <= (others => '0');
            else
                spi_clk_en <= '0';
            end if;
        end if;
    end process;

    process(clk)
    begin
        if rising_edge(clk) then
            if spi_clk_en = '1' then
                if spi_start = '1' then
                    spi_busy <= '1';
                    oled_cs <= '0';
                    if is_command = '1' then oled_dc <= '0'; else oled_dc <= '1'; end if;
                    oled_sdin <= spi_data(spi_bit_cnt);
                    s_sclk_reg <= '0'; spi_start <= '0';
                elsif spi_busy = '1' then
                    s_sclk_reg <= not s_sclk_reg;
                    if s_sclk_reg = '1' then
                        if spi_bit_cnt = 0 then
                            spi_busy <= '0';
                            oled_cs <= '1'; spi_bit_cnt <= 7;
                        else
                            oled_sdin <= spi_data(spi_bit_cnt - 1);
                            spi_bit_cnt <= spi_bit_cnt - 1;
                        end if;
                    end if;
                end if;
                
                if spi_busy = '0' and spi_start = '0' then
                    case state is
                        when POWER_ON =>
                            oled_pmoden <= '1';
                            oled_vccen <= '0'; oled_res <= '1';
                            oled_cs <= '1'; oled_dc <= '1'; oled_sdin <= '0';
                            -- Dar tiempo al VDD a estabilizarse (~40ms)
                            if delay_cnt < 500000 then delay_cnt <= delay_cnt + 1;
                            else delay_cnt <= (others => '0'); state <= DO_RESET;
                            end if;

                        when DO_RESET =>
                            -- Ciclo de Reset Hardware blindado (Low y luego High)
                            if delay_cnt < 250000 then 
                                oled_res <= '0'; -- 20ms en bajo
                                delay_cnt <= delay_cnt + 1;
                            elsif delay_cnt < 500000 then
                                oled_res <= '1'; -- 20ms en alto para despertar
                                delay_cnt <= delay_cnt + 1;
                            else 
                                delay_cnt <= (others => '0'); 
                                state <= INIT_OLED; 
                            end if;
                            
                        when INIT_OLED =>
                            if init_idx < 32 then
                                is_command <= '1';
                                spi_data <= INIT_CMDS(init_idx); spi_start <= '1'; 
                                init_idx <= init_idx + 1; return_state <= INIT_OLED; state <= SEND_SPI;
                            else init_idx <= 0; state <= CLEAR_OLED; end if;

                        when CLEAR_OLED =>
                            if clr_idx < 5 then
                                is_command <= '1';
                                spi_data <= CLEAR_CMDS(clr_idx); spi_start <= '1'; 
                                clr_idx <= clr_idx + 1; return_state <= CLEAR_OLED; state <= SEND_SPI;
                            else
                                -- ¡TIEMPO DE ESPERA CRÍTICO! 
                                -- Le damos ~20ms para que vacíe la RAM tranquilamente y desaparezca el ruido.
                                if delay_cnt < 250000 then delay_cnt <= delay_cnt + 1;
                                else delay_cnt <= (others => '0'); state <= WAIT_VCCEN; end if;
                            end if;
                            
                        when WAIT_VCCEN =>
                            oled_vccen <= '1';
                            -- 100ms reales para estabilizar la alimentación del panel antes de encender
                            if delay_cnt < 1250000 then delay_cnt <= delay_cnt + 1; 
                            else delay_cnt <= (others => '0'); state <= TURN_ON_DISPLAY;
                            end if;

                        when TURN_ON_DISPLAY =>
                            is_command <= '1';
                            spi_data <= x"AF"; spi_start <= '1'; return_state <= CMD_15; state <= SEND_SPI;

                        -- MÓDULO SSD1331 RGB: Ventanas físicas de 6x8 píxeles
                        when CMD_15  => 
                            is_command <= '1';
                            spi_data <= x"15"; spi_start <= '1'; return_state <= CMD_C_S; state <= SEND_SPI;
                        
                        when CMD_C_S => 
                            is_command <= '1';
                            spi_data <= std_logic_vector(to_unsigned((char_idx mod 16) * 6, 8)); 
                            spi_start <= '1'; return_state <= CMD_C_E; state <= SEND_SPI;
                            
                        when CMD_C_E => 
                            is_command <= '1'; 
                            spi_data <= std_logic_vector(to_unsigned(((char_idx mod 16) * 6) + 5, 8)); 
                            spi_start <= '1'; return_state <= CMD_75; state <= SEND_SPI;
                            
                        when CMD_75  => 
                            is_command <= '1'; spi_data <= x"75"; spi_start <= '1'; return_state <= CMD_R_S; state <= SEND_SPI;
                            
                        when CMD_R_S => 
                            is_command <= '1'; 
                            -- Offset de 16 píxeles para centrar el texto verticalmente
                            spi_data <= std_logic_vector(to_unsigned(16 + ((char_idx / 16) * 8), 8)); 
                            spi_start <= '1'; return_state <= CMD_R_E; state <= SEND_SPI;
                            
                        when CMD_R_E => 
                            is_command <= '1'; 
                            spi_data <= std_logic_vector(to_unsigned(23 + ((char_idx / 16) * 8), 8)); 
                            spi_start <= '1'; return_state <= FETCH_CHAR; state <= SEND_SPI;

                        when FETCH_CHAR => 
                            ascii_actual <= linea_lcd( ((63 - char_idx)*8)+7 downto (63 - char_idx)*8 );
                            fila_y <= 0; col_x <= 5; state <= FETCH_ROW;

                        when FETCH_ROW  => state <= SEND_PIXEL_H;
                        
                        when SEND_PIXEL_H =>
                            is_command <= '0';
                            if pixel_fila(col_x) = '1' then spi_data <= x"07"; else spi_data <= x"00"; end if;
                            spi_start <= '1'; return_state <= SEND_PIXEL_L;
                            state <= SEND_SPI;
                            
                        when SEND_PIXEL_L =>
                            is_command <= '0';
                            if pixel_fila(col_x) = '1' then spi_data <= x"E0"; else spi_data <= x"00"; end if;
                            spi_start <= '1'; return_state <= NEXT_PIXEL;
                            state <= SEND_SPI;

                        when NEXT_PIXEL =>
                            if col_x > 0 then
                                col_x <= col_x - 1;
                                state <= SEND_PIXEL_H;
                            else
                                col_x <= 5;
                                if fila_y < 7 then
                                    fila_y <= fila_y + 1;
                                    state <= FETCH_ROW;
                                else
                                    if char_idx < 63 then 
                                        char_idx <= char_idx + 1;
                                    else 
                                        char_idx <= 0;
                                    end if;
                                    state <= CMD_15;
                                end if;
                            end if;

                        when SEND_SPI => state <= return_state;
                    end case;
                end if;
            end if;
        end if;
    end process;
end Behavioral;