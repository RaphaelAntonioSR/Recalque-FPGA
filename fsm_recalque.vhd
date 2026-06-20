library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity fsm_recalque is
    Port (
        clk   : in  STD_LOGIC;
        Reset : in  STD_LOGIC;
        BMax  : in  STD_LOGIC;
        BMin  : in  STD_LOGIC;
        BCis  : in  STD_LOGIC;
        Bomba : out STD_LOGIC;
        Led_R : out STD_LOGIC; -- Elemento Vermelho (0 = Aceso)
        Led_G : out STD_LOGIC; -- Elemento Verde (0 = Aceso)
        Led_B : out STD_LOGIC  -- Elemento Azul (0 = Aceso)
    );
end fsm_recalque;

architecture Behavioral of fsm_recalque is
    type state_type is (OCIOSO, BOMBEANDO, ERRO_CIST, ERRO_SENS);
    signal state, next_state : state_type;
begin

    process(clk)
    begin
        if rising_edge(clk) then
            if Reset = '1' then
                state <= OCIOSO;
            else
                state <= next_state;
            end if;
        end if;
    end process;

    process(state, BMax, BMin, BCis)
    begin
        -- LÓGICA INVERTIDA PARA O LED RGB: '1' deixa o LED apagado
        next_state <= state; 
        Bomba <= '0';  -- Bomba não é invertida (1 liga, 0 desliga)
        Led_R <= '1';  
        Led_G <= '1';  
        Led_B <= '1';  

        case state is
            when OCIOSO =>
                Bomba <= '0';
                Led_B <= '0'; -- Envia '0' para acender o AZUL
                
                if BCis = '0' then
                    next_state <= ERRO_CIST;
                elsif BCis = '1' then
                    if BMax = '0' and BMin = '0' then
                        next_state <= ERRO_SENS;
                    elsif BMax = '1' and BMin = '0' then
                        next_state <= BOMBEANDO;
                    end if;
                end if;

            when BOMBEANDO =>
                Bomba <= '1';
                Led_G <= '0'; -- Envia '0' para acender o VERDE
                
                if BCis = '0' then
                    next_state <= ERRO_CIST;
                elsif BCis = '1' then
                    if BMax = '0' and BMin = '0' then
                        next_state <= ERRO_SENS;
                    elsif BMax = '0' and BMin = '1' then
                        next_state <= OCIOSO;
                    end if;
                end if;

            when ERRO_CIST =>
                Bomba <= '0';
                Led_R <= '0'; -- Envia '0' para acender o VERMELHO
                next_state <= ERRO_CIST;

            when ERRO_SENS =>
                Bomba <= '0';
                Led_R <= '0'; -- Envia '0' para acender o VERMELHO
                next_state <= ERRO_SENS;
                
            when others =>
                next_state <= OCIOSO;
        end case;
    end process;

end Behavioral;