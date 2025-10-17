library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_registre_dcc is
end tb_registre_dcc;

architecture Behavioral of tb_registre_dcc is

    -- Composant à tester
    component REGISTRE_DCC
        Port (
            CLK       : in  std_logic;
            RESET     : in  std_logic;
            TRAME_IN  : in  std_logic_vector(50 downto 0);
            COM_REG   : in  std_logic_vector(1 downto 0); -- (01) LOAD, (10) SHIFT
            BIT_OUT   : out std_logic
        );
    end component;

    -- Signaux
    signal CLK      : std_logic := '0';
    signal RESET    : std_logic := '0';
    signal TRAME_IN : std_logic_vector(50 downto 0) := (others => '0');
    signal COM_REG  : std_logic_vector(1 downto 0) := "00";
    signal BIT_OUT  : std_logic;

    constant CLK_PERIOD : time := 10 ns;

begin

    -- Instanciation du composant
    UUT: REGISTRE_DCC
        port map (
            CLK      => CLK,
            RESET    => RESET,
            TRAME_IN => TRAME_IN,
            COM_REG  => COM_REG,
            BIT_OUT  => BIT_OUT
        );

    -- Génération de l'horloge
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
        -- Reset initial
        RESET <= '1';
        wait for 20 ns;
        RESET <= '0';
        wait for 20 ns;

        -- Charger une trame
        TRAME_IN <= "101010110010101010101010101010101010101010101010101"; -- 51 bits
        COM_REG <= "01"; -- Commande de chargement
        wait for CLK_PERIOD;
        COM_REG <= "00"; -- Désactiver les commandes

        -- Décaler les bits un à un
        for i in 0 to 50 loop
            COM_REG <= "10"; -- Commande de décalage
            wait for CLK_PERIOD;
            COM_REG <= "00"; -- Désactiver
            wait for CLK_PERIOD;
        end loop;

        -- Fin du test
        assert false report "Fin du test REGISTRE_DCC" severity note;

        wait;
    end process;

end Behavioral;
