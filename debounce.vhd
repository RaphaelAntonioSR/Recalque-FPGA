library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity debounce is
    Generic (
        -- Para um clock de 50 MHz, 1.000.000 de ciclos = 20 ms de atraso
        -- Tempo suficiente para estabilizar chaves mecânicas padrão
        DELAY_CYCLES : integer := 1000000 
    );
    Port (
        clk        : in  STD_LOGIC;
        button_in  : in  STD_LOGIC;
        button_out : out STD_LOGIC
    );
end debounce;

architecture Behavioral of debounce is
    signal counter    : integer range 0 to DELAY_CYCLES := 0;
    signal stable_out : STD_LOGIC := '0';
    signal last_state : STD_LOGIC := '0';
begin
    process(clk)
    begin
        if rising_edge(clk) then
            -- Verifica se houve mudança no estado da entrada
            if (button_in /= last_state) then
                counter <= 0;
                last_state <= button_in;
            elsif (counter < DELAY_CYCLES) then
                counter <= counter + 1;
            else
                -- Se o contador atingiu o máximo, o sinal está estável
                stable_out <= last_state;
            end if;
        end if;
    end process;

    button_out <= stable_out;
end Behavioral;