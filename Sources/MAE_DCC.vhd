library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity MAE_DCC is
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
end MAE_DCC;

architecture Behavioral of MAE_DCC is

    type etat_type is (
        IDLE, LOAD, SHIFT, WAIT_BIT, SEND_0, SEND_1, CHECK_END, START_TEMPO_STATE
    );
    signal etat, etat_suivant : etat_type;

    signal compteur_bit : integer range 0 to 80 := 0;

begin

    -- Process : machine à états + compteur
    process(CLK, RESET)
    begin
        if RESET = '1' then
            etat <= IDLE;
            compteur_bit <= 0;
        elsif rising_edge(CLK) then
            etat <= etat_suivant;

            if etat = SHIFT then
                compteur_bit <= compteur_bit + 1; --incrémentation compteur quand état shift
            elsif etat = IDLE then
                compteur_bit <= 0; -- remise à zéro si état idle
            else
                compteur_bit <= compteur_bit; -- sinon rien
            end if;

            if compteur_bit > 51 then
                compteur_bit <= 0; -- si compteur dépasse taille trame on remet à zéro
            end if;
        end if;
    end process;

    -- Process combinatoire : logique d'évolution des états
    process(etat, BIT_OUT, FIN_BIT_0, FIN_BIT_1, FIN_TEMPO, compteur_bit)
    begin
        case etat is
            when IDLE =>
                etat_suivant <= LOAD;

            when LOAD =>
                etat_suivant <= SHIFT;

            when SHIFT =>
                etat_suivant <= WAIT_BIT;

            when WAIT_BIT =>
                if BIT_OUT = '1' then
                    etat_suivant <= SEND_1; -- si bit out est à 1 on va vers send 1
                elsif BIT_OUT = '0' then
                    etat_suivant <= SEND_0; -- si bit out est à 0 on va vers send 0
                end if;

            when SEND_0 =>
                if FIN_BIT_0 = '1' then
                    etat_suivant <= CHECK_END;
                elsif FIN_BIT_0 = '0' then
                    etat_suivant <= SEND_0;
                end if;

            when SEND_1 =>
                if FIN_BIT_1 = '1' then
                    etat_suivant <= CHECK_END;
                elsif FIN_BIT_1 = '0' then
                    etat_suivant <= SEND_1;
                end if;

            when CHECK_END =>
                if compteur_bit = 51 then
                    etat_suivant <= START_TEMPO_STATE; -- si on a généré toute la trame on passe à l'état start tempo state
                else
                    etat_suivant <= SHIFT; -- sinon on repasse à l'état shift
                end if;

            when START_TEMPO_STATE =>
                etat_suivant <= START_TEMPO_STATE;
                if FIN_TEMPO = '1' then
                    etat_suivant <= IDLE;
                end if;
        end case;
    end process;

    -- Process de sortie : toutes les sorties définies pour chaque état
    process(etat)
    begin
        case etat is
            when IDLE =>
                COM_REG     <= "00";
                GO_BIT_0    <= '0';
                GO_BIT_1    <= '0';
                START_TEMPO <= '0';

            when LOAD =>
                COM_REG     <= "01";
                GO_BIT_0    <= '0';
                GO_BIT_1    <= '0';
                START_TEMPO <= '1';

            when SHIFT =>
                COM_REG     <= "10";
                GO_BIT_0    <= '0';
                GO_BIT_1    <= '0';
                START_TEMPO <= '0';

            when WAIT_BIT =>
                COM_REG     <= "00";
                GO_BIT_0    <= '0';
                GO_BIT_1    <= '0';
                START_TEMPO <= '0';

            when SEND_0 =>
                COM_REG     <= "00";
                GO_BIT_0    <= '1';
                GO_BIT_1    <= '0';
                START_TEMPO <= '0';

            when SEND_1 =>
                COM_REG     <= "00";
                GO_BIT_0    <= '0';
                GO_BIT_1    <= '1';
                START_TEMPO <= '0';

            when CHECK_END =>
                COM_REG     <= "00";
                GO_BIT_0    <= '0';
                GO_BIT_1    <= '0';
                START_TEMPO <= '0';

            when START_TEMPO_STATE =>
                COM_REG     <= "00";
                GO_BIT_0    <= '0';
                GO_BIT_1    <= '0';
                START_TEMPO <= '1';
        end case;
    end process;

end Behavioral;
