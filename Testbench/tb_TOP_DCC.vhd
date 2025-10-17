library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_Top_DCC is
end tb_Top_DCC;

architecture Behavioral of tb_Top_DCC is

    -- Composant à tester
    component Top_DCC
        Port (
            Reset        : in  std_logic;
            Clk_100MHz   : in  std_logic;
            Interrupteur : in  std_logic_vector(7 downto 0);
            DCC_OUT      : out std_logic
        );
    end component;

    -- Signaux de test
    signal Reset        : std_logic := '0';
    signal Clk_100MHz   : std_logic := '0';
    signal Interrupteur : std_logic_vector(7 downto 0) := (others => '0');
    signal DCC_OUT      : std_logic;

    constant CLK_PERIOD : time := 10 ns;  -- 100 MHz = 10 ns période

begin

    -- Instanciation
    UUT: Top_DCC
        port map (
            Reset        => Reset,
            Clk_100MHz   => Clk_100MHz,
            Interrupteur => Interrupteur,
            DCC_OUT      => DCC_OUT
        );

    -- Génération de l'horloge 100 MHz
    process
    begin
        while true loop
            Clk_100MHz <= '0';
            wait for CLK_PERIOD/2;
            Clk_100MHz <= '1';
            wait for CLK_PERIOD/2;
        end loop;
    end process;

    process
    begin
        -- Reset initial
        Reset <= '1';
        Interrupteur <= "10000000";  -- Déjà activer Interrupteur 7
        wait for 30 ns; -- attente
        Reset <= '0';
        wait for 20 ns;

        wait for 12 ms; -- Laisser tourner pour envoyer la trame complète
        
        -- Désactiver tous les interrupteurs
        Interrupteur <= (others => '0');
        wait for 20 us;

        -- Deuxième test : activer interrupteur(5) pour allumer les phares
        Interrupteur <= "00100000"; -- Seul interrupteur 5 actif
        wait for 12 ms;

        -- Désactiver
        Interrupteur <= (others => '0');
        wait for 20 us;

        -- Fin du test
        assert false report "Fin de la simulation du Top_DCC" severity note;
        wait;
    end process;

end Behavioral;