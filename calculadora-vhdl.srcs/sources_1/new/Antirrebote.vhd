library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Antirrebote is
    Generic (
        TIEMPO_ESPERA : integer := 20 
    );
    Port (
        clk      : in  STD_LOGIC;
        btn_in   : in  STD_LOGIC;  
        btn_out  : out STD_LOGIC   
    );
end Antirrebote;

architecture Behavioral of Antirrebote is
    signal flip1, flip2 : std_logic := '0';
    
    -- ¡LIBERADO! Ya no tiene el límite 'range' problemático
    signal contador : integer := 0;
    signal estado_estable : std_logic := '0';

begin
    process(clk)
    begin
        if rising_edge(clk) then
            flip1 <= btn_in;
            flip2 <= flip1;
            
            if flip2 /= estado_estable then
                contador <= contador + 1;
                
                -- Cambiamos a '>=' por máxima seguridad
                if contador >= TIEMPO_ESPERA then
                    estado_estable <= flip2; 
                    contador <= 0;           
                end if;
            else
                contador <= 0;
            end if;
        end if;
    end process;

    btn_out <= estado_estable;
end Behavioral;