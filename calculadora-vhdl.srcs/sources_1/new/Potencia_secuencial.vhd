library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Potencia_Secuencial is
    Port (
        clk     : in  STD_LOGIC;
        start   : in  STD_LOGIC;
        A       : in  STD_LOGIC_VECTOR (7 downto 0);
        B       : in  STD_LOGIC_VECTOR (7 downto 0);
        done    : out STD_LOGIC;
        err_ovf : out STD_LOGIC; 
        Res     : out STD_LOGIC_VECTOR (15 downto 0)
    );
end Potencia_Secuencial;

architecture Hardware_Secuencial of Potencia_Secuencial is
    type state_type is (IDLE, CALCULANDO, FINALIZADO);
    signal estado : state_type := IDLE;

    signal base          : signed(15 downto 0);
    signal acumulador    : signed(31 downto 0);
    signal exponente     : integer range -128 to 127;
    signal overflow_flag : std_logic := '0'; 
begin
    process(clk)
    begin
        if rising_edge(clk) then
            case estado is
                when IDLE =>
                    done <= '0';
                    err_ovf <= '0';
                    overflow_flag <= '0';
                    if start = '1' then
                        base <= resize(signed(A), 16);
                        exponente <= to_integer(signed(B));
                        acumulador <= to_signed(1, 32);

                        if signed(B) < 0 then
                            acumulador <= (others => '0');
                            estado <= FINALIZADO;
                        elsif signed(B) = 0 then
                            estado <= FINALIZADO;
                        else
                            estado <= CALCULANDO;
                        end if;
                    end if;

                when CALCULANDO =>
                    if acumulador > 32767 or acumulador < -32768 then
                        overflow_flag <= '1'; 
                        estado <= FINALIZADO; 
                    else
                        if exponente > 0 then
                            acumulador <= resize(acumulador, 16) * base;
                            exponente <= exponente - 1;
                        else
                            estado <= FINALIZADO;
                        end if;
                    end if;

                when FINALIZADO =>
                    if overflow_flag = '1' then
                        Res <= (others => '0'); 
                        err_ovf <= '1';         
                    else
                        Res <= std_logic_vector(resize(acumulador, 16));
                        err_ovf <= '0';
                    end if;

                    done <= '1'; 
                    
                    if start = '0' then 
                        estado <= IDLE;
                    end if;
            end case;
        end if;
    end process;
end Hardware_Secuencial;