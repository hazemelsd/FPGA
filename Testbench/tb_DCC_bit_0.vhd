library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_dcc_bit_0 is
end tb_dcc_bit_0;

architecture Behavioral of tb_dcc_bit_0 is

    -- Composant à tester
    component DCC_BIT_0
        Port (
            CLK_100MHz : in  std_logic;
            CLK_1MHz   : in  std_logic;
            RESET      : in  std_logic;
            GO         : in  std_logic;
            DCC_OUT    : out std_logic;
            FIN        : out std_logic
        );
    end component;

    -- Signaux
    signal CLK_100MHz : std_logic := '0';
    signal CLK_1MHz   : std_logic := '0';
    signal RESET      : std_logic := '0';
    signal GO         : std_logic := '0';
    signal DCC_OUT    : std_logic;
    signal FIN        : std_logic;

    constant CLK_100MHz_PERIOD : time := 10 ns;  -- 100MHz = 10ns
    constant CLK_1MHz_PERIOD   : time := 1000 ns; -- 1MHz = 1000ns

begin

    -- Instanciation
    UUT: DCC_BIT_0
        port map (
            CLK_100MHz => CLK_100MHz,
            CLK_1MHz   => CLK_1MHz,
            RESET      => RESET,
            GO         => GO,
            DCC_OUT    => DCC_OUT,
            FIN        => FIN
        );

    -- Horloge 100 MHz
    process
    begin
        while true loop
            CLK_100MHz <= '0';
            wait for CLK_100MHz_PERIOD / 2;
            CLK_100MHz <= '1';
            wait for CLK_100MHz_PERIOD / 2;
        end loop;
    end process;

    -- Horloge 1 MHz
    process
    begin
        while true loop
            CLK_1MHz <= '0';
            wait for CLK_1MHz_PERIOD / 2;
            CLK_1MHz <= '1';
            wait for CLK_1MHz_PERIOD / 2;
        end loop;
    end process;


    process
    begin
        -- Reset initial
        RESET <= '1';
        wait for 20 ns;
        RESET <= '0';
        wait for 20 ns;

        -- Impulsion GO pour démarrer l'envoi d'un bit
        GO <= '1';
        wait for 3 * CLK_100MHz_PERIOD;
        GO <= '0';

        -- Attendre largement assez pour voir LOW 100µs + HIGH 100µs
        wait for 1000 us;

        assert false report "Fin du test DCC_BIT_0" severity note;

        wait;
    end process;

end Behavioral;
