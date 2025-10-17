library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Top_DCC is
    Port (
        Reset        : in  std_logic;
        Clk_100MHz   : in  std_logic;
        Interrupteur : in  std_logic_vector(7 downto 0);
        DCC_OUT      : out std_logic
    );
end Top_DCC;

architecture Behavioral of Top_DCC is

    -- Signaux internes
    signal Clk_1MHz       : std_logic;
    signal Trame_DCC      : std_logic_vector(50 downto 0);
    signal BIT_OUT        : std_logic;
    signal COM_REG        : std_logic_vector(1 downto 0);
    signal GO_BIT_0       : std_logic;
    signal GO_BIT_1       : std_logic;
    signal FIN_BIT_0      : std_logic;
    signal FIN_BIT_1      : std_logic;
    signal START_TEMPO    : std_logic;
    signal FIN_TEMPO      : std_logic;
    signal DCC_BIT0_OUT   : std_logic;
    signal DCC_BIT1_OUT   : std_logic;

begin

    -- 1. Générateur d'Horloge 1MHz
    clkdiv : entity work.CLK_DIV
        port map (
            Reset   => Reset,
            Clk_In  => Clk_100MHz,
            Clk_Out => Clk_1MHz
        );

    -- 2. Générateur de trame DCC
    generateur_trame : entity work.DCC_FRAME_GENERATOR
        port map (
            Interrupteur => Interrupteur,
            Trame_DCC    => Trame_DCC
        );

    -- 3. Registre à décalage DCC
    registre_dcc : entity work.REGISTRE_DCC
        port map (
            CLK      => Clk_100MHz,
            RESET    => Reset,
            TRAME_IN => Trame_DCC,
            COM_REG  => COM_REG,
            BIT_OUT  => BIT_OUT
        );

    -- 4. Machine à états DCC
    mae_dcc : entity work.MAE_DCC
        port map (
            CLK         => Clk_100MHz,
            RESET       => Reset,
            BIT_OUT     => BIT_OUT,
            FIN_BIT_0   => FIN_BIT_0,
            FIN_BIT_1   => FIN_BIT_1,
            FIN_TEMPO   => FIN_TEMPO,
            COM_REG     => COM_REG,
            GO_BIT_0    => GO_BIT_0,
            GO_BIT_1    => GO_BIT_1,
            START_TEMPO => START_TEMPO
        );

    -- 5. Générateur de bit DCC 0
    dcc_bit_0 : entity work.DCC_BIT_0
        port map (
            CLK_100MHz => Clk_100MHz,
            CLK_1MHz   => Clk_1MHz,
            RESET      => Reset,
            GO         => GO_BIT_0,
            DCC_OUT    => DCC_BIT0_OUT,
            FIN        => FIN_BIT_0
        );

    -- 6. Générateur de bit DCC 1
    dcc_bit_1 : entity work.DCC_BIT_1
        port map (
            CLK_100MHz => Clk_100MHz,
            CLK_1MHz   => Clk_1MHz,
            RESET      => Reset,
            GO         => GO_BIT_1,
            DCC_OUT    => DCC_BIT1_OUT,
            FIN        => FIN_BIT_1
        );

    -- 7. Compteur de tempo
    compteur_tempo : entity work.COMPTEUR_TEMPO
        port map (
            Clk          => Clk_100MHz,
            Reset        => Reset,
            Clk1M        => Clk_1MHz,
            Start_Tempo  => START_TEMPO,
            Fin_Tempo    => FIN_TEMPO
        );

    -- 8. Sélection finale DCC_OUT
    DCC_OUT <= DCC_BIT0_OUT or DCC_BIT1_OUT;

end Behavioral;
