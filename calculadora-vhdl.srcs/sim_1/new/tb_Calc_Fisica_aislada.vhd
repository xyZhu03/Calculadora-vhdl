library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_Calc_Fisica_aislada is
end tb_Calc_Fisica_aislada;

architecture behavior of tb_Calc_Fisica_aislada is

    signal clk        : std_logic := '0';
    signal btnU       : std_logic := '0';
    signal btnC       : std_logic := '0';
    signal btnD       : std_logic := '0';
    signal sw         : std_logic_vector(7 downto 0) := (others => '0');
    
    signal led        : std_logic_vector(15 downto 0);
    signal disp_val   : std_logic_vector(15 downto 0);
    signal dbg_reg_A  : signed(7 downto 0);
    signal dbg_reg_B  : signed(7 downto 0);
    signal dbg_reg_Op : std_logic_vector(2 downto 0);
    signal fase_A, fase_Op, fase_B, fase_Res, error_math : std_logic;

    constant clk_period : time := 10 ns;
    signal end_sim : boolean := false;

begin
    uut: entity work.Calc_Fisica
        PORT MAP (
            clk => clk, btnU => btnU, btnC => btnC, btnD => btnD, sw => sw,
            led => led, disp_val => disp_val,
            dbg_reg_A => dbg_reg_A, dbg_reg_B => dbg_reg_B, dbg_reg_Op => dbg_reg_Op,
            fase_A => fase_A, fase_Op => fase_Op, fase_B => fase_B, fase_Res => fase_Res, error_math => error_math
        );

    clk_process :process
    begin
        while not end_sim loop
            clk <= '0'; wait for clk_period/2;
            clk <= '1'; wait for clk_period/2;
        end loop;
        wait;
    end process;

    stim_proc: process
        procedure click(signal btn : out std_logic) is
        begin
            btn <= '1'; wait for 50 ns; btn <= '0'; wait for 50 ns; 
        end procedure;
    begin        
        wait for 100 ns;
        report "INICIANDO PRUEBA DEL NUCLEO ARITMETICO AISLADO";

        click(btnD); 
        wait for 100 ns;

        report "TEST: 15 + 10 = 25";
        sw <= "00001111"; wait for 20 ns; click(btnU); 
        sw <= "00000000"; wait for 20 ns; click(btnU); 
        sw <= "00001010"; wait for 20 ns; click(btnC); 
        
        wait for 200 ns;
        
        report "TEST: 7 * 3 = 21";
        click(btnD); wait for 50 ns;
        sw <= "00000111"; wait for 20 ns; click(btnU); 
        sw <= "00000010"; wait for 20 ns; click(btnU); 
        sw <= "00000011"; wait for 20 ns; click(btnC); 
        
        wait for 200 ns;

        report "NUCLEO AISLADO COMPLETADO CON EXITO";
        end_sim <= true; 
        wait;
    end process;
end behavior;