library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity DCC_BIT_1 is
    Port (
        CLK_100MHz : in  std_logic;
        CLK_1MHz   : in  std_logic;
        RESET      : in  std_logic;
        GO         : in  std_logic;
        DCC_OUT    : out std_logic;
        FIN        : out std_logic
    );
end DCC_BIT_1;

architecture Behavioral of DCC_BIT_1 is

    -- États
    type etat_type is (IDLE, LOW_PHASE, HIGH_PHASE);
    signal etat, etat_suivant : etat_type;

    -- Compteur sur integer
    signal compteur : integer range 0 to 116 := 0;

    -- Signaux internes
    signal DCC_OUT_i : std_logic := '0';
    signal FIN_i     : std_logic := '0';
    signal GO_sync   : std_logic := '0'; -- Synchronisation du GO

begin



    -- Process FSM (piloté par CLK_100MHz)
    process(CLK_100MHz, RESET)
    begin
        if RESET = '1' then
            etat <= IDLE;
            GO_sync <= '0';
        elsif rising_edge(CLK_100MHz) then
            -- Capture GO
            if GO = '1' then
                GO_sync <= '1';
            end if;

            etat <= etat_suivant;

            -- Effacer GO_sync au passage IDLE -> LOW_PHASE
            if (etat = IDLE and etat_suivant = LOW_PHASE) or (etat = HIGH_PHASE and etat_suivant = IDLE) then
                GO_sync <= '0';
            end if;

        end if;
    end process;

    -- Process compteur (piloté par CLK_1MHz)
    process(CLK_1MHz, RESET)
    begin
        if RESET = '1' then
            compteur <= 0;
        elsif rising_edge(CLK_1MHz) then
            if (etat = LOW_PHASE or etat = HIGH_PHASE) then
                if compteur < 115 then
                    compteur <= compteur + 1;
                else
                    compteur <= 0;
                end if;
            else
                compteur <= 0;
            end if;
        end if;
    end process;

    -- Logique combinatoire FSM
    process(etat, GO_sync, compteur)
    begin
        DCC_OUT_i <= '0';
        FIN_i<='0';
        case etat is

            when IDLE =>
                if GO_sync = '1' then
                    etat_suivant <= LOW_PHASE;
                end if;

            when LOW_PHASE =>
                DCC_OUT_i <= '0';
                if compteur = 57 then
                    etat_suivant <= HIGH_PHASE;
                end if;

            when HIGH_PHASE =>
                DCC_OUT_i <= '1';
                if compteur = 115 then
                    etat_suivant <= IDLE;
                    FIN_i<='1';
                end if;

        end case;
    end process;
    
    -- Sorties
    DCC_OUT <= DCC_OUT_i;
    FIN     <= FIN_i;
    
end Behavioral;
