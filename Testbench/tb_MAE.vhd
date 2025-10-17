library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_mae_dcc is
end tb_mae_dcc;

architecture Behavioral of tb_mae_dcc is

    component MAE_DCC
        Port (
            CLK         : in  std_logic;
            RESET       : in  std_logic;
            BIT_OUT     : in  std_logic;
            FIN_BIT_0   : in  std_logic;
            FIN_BIT_1   : in  std_logic;
            FIN_TEMPO   : in  std_logic;
            COM_REG     : out std_logic_vector(1 downto 0);
            GO_BIT_0    : out std_logic;
            GO_BIT_1    : out std_logic;
            START_TEMPO : out std_logic
        );
    end component;

    signal CLK         : std_logic := '0';
    signal RESET       : std_logic := '0';
    signal BIT_OUT     : std_logic := '0';
    signal FIN_BIT_0   : std_logic := '0';
    signal FIN_BIT_1   : std_logic := '0';
    signal FIN_TEMPO   : std_logic := '0';

    signal COM_REG     : std_logic_vector(1 downto 0);
    signal GO_BIT_0    : std_logic;
    signal GO_BIT_1    : std_logic;
    signal START_TEMPO : std_logic;

    constant CLK_PERIOD : time := 10 ns;

begin

    UUT: MAE_DCC
        port map (
            CLK         => CLK,
            RESET       => RESET,
            BIT_OUT     => BIT_OUT,
            FIN_BIT_0   => FIN_BIT_0,
            FIN_BIT_1   => FIN_BIT_1,
            FIN_TEMPO   => FIN_TEMPO,
            COM_REG     => COM_REG,
            GO_BIT_0    => GO_BIT_0,
            GO_BIT_1    => GO_BIT_1,
            START_TEMPO => START_TEMPO
        );

    process
    begin
        while true loop
            CLK <= '0';
            wait for CLK_PERIOD / 2;
            CLK <= '1';
            wait for CLK_PERIOD / 2;
        end loop;
    end process;

    process
    begin
        -- Reset
        RESET <= '1';
        wait for 20 ns;
        RESET <= '0';
        wait for 30 ns;

        -- Envoi de 6 bits alternés 0/1
        for i in 0 to 5 loop
            if i mod 2 = 0 then
                BIT_OUT <= '0';
                wait for 50 ns;
                FIN_BIT_0 <= '1';
                wait for CLK_PERIOD;
                FIN_BIT_0 <= '0';
            else
                BIT_OUT <= '1';
                wait for 50 ns;
                FIN_BIT_1 <= '1';
                wait for CLK_PERIOD;
                FIN_BIT_1 <= '0';
            end if;
            wait for 20 ns;
        end loop;

        -- Simulation fin tempo
        wait for 100 ns;
        FIN_TEMPO <= '1';
        wait for CLK_PERIOD;
        FIN_TEMPO <= '0';

        wait for 100 ns;
        assert false report "Simulation complète de MAE_DCC terminée" severity note;
        wait;
    end process;

end Behavioral;
