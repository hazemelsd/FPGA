library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity REGISTRE_DCC is
    Port (
        CLK       : in  std_logic;
        RESET     : in  std_logic;
        TRAME_IN  : in  std_logic_vector(50 downto 0);
        COM_REG   : in  std_logic_vector(1 downto 0); -- (01) = LOAD, (10) = SHIFT
        BIT_OUT   : out std_logic
    );
end REGISTRE_DCC;

architecture Behavioral of REGISTRE_DCC is

    signal trame_reg : std_logic_vector(50 downto 0) := (others => '0');

begin

    process(CLK, RESET)
    begin
        if RESET = '1' then
            trame_reg <= (others => '0');
            BIT_OUT <= '0';
        elsif rising_edge(CLK) then
            case COM_REG is
                when "01" => -- LOAD
                    trame_reg <= TRAME_IN;
                when "10" => -- SHIFT
                    BIT_OUT <= trame_reg(50);
                    trame_reg <= trame_reg(49 downto 0) & '0'; -- Décalage à gauche
                when others =>
                    trame_reg <= trame_reg; -- Rien
            end case;
        end if;
    end process;

end Behavioral;