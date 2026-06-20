library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity sistema_recalque_top is
    Port (
        clk_50MHz    : in  STD_LOGIC;
        btn_reset    : in  STD_LOGIC;
        sw_bmax      : in  STD_LOGIC;
        sw_bmin      : in  STD_LOGIC;
        sw_bcis      : in  STD_LOGIC;
        -- Substituímos o led_bomba pelas 3 cores
        led_vermelho : out STD_LOGIC;
        led_verde    : out STD_LOGIC;
        led_azul     : out STD_LOGIC
    );
end sistema_recalque_top;

architecture Structural of sistema_recalque_top is

    signal rst_clean  : STD_LOGIC;
    signal bmax_clean : STD_LOGIC;
    signal bmin_clean : STD_LOGIC;
    signal bcis_clean : STD_LOGIC;

    component debounce is
        Generic ( DELAY_CYCLES : integer := 1000000 );
        Port ( clk : in STD_LOGIC; button_in : in STD_LOGIC; button_out : out STD_LOGIC );
    end component;

    component fsm_recalque is
        Port (
            clk   : in  STD_LOGIC;
            Reset : in  STD_LOGIC;
            BMax  : in  STD_LOGIC;
            BMin  : in  STD_LOGIC;
            BCis  : in  STD_LOGIC;
            Bomba : out STD_LOGIC;
            Led_R : out STD_LOGIC;
            Led_G : out STD_LOGIC;
            Led_B : out STD_LOGIC
        );
    end component;

begin

    deb_reset: debounce port map(clk => clk_50MHz, button_in => btn_reset, button_out => rst_clean);
    deb_bmax:  debounce port map(clk => clk_50MHz, button_in => sw_bmax,   button_out => bmax_clean);
    deb_bmin:  debounce port map(clk => clk_50MHz, button_in => sw_bmin,   button_out => bmin_clean);
    deb_bcis:  debounce port map(clk => clk_50MHz, button_in => sw_bcis,   button_out => bcis_clean);

    fsm_inst: fsm_recalque port map(
        clk   => clk_50MHz,
        Reset => rst_clean,
        BMax  => bmax_clean,
        BMin  => bmin_clean,
        BCis  => bcis_clean,
        Bomba => open, -- A saída 'Bomba' real pode ficar aberta se quisermos apenas acender os LEDs
        Led_R => led_vermelho,
        Led_G => led_verde,
        Led_B => led_azul
    );

end Structural;