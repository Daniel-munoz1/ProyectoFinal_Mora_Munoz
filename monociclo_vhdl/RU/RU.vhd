
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity RU is
    port (
        clk       : in std_logic;
        reset     : in std_logic;
        RegWrite  : in std_logic;
        rs1       : in std_logic_vector(4 downto 0);
        rs2       : in std_logic_vector(4 downto 0);
        rd        : in std_logic_vector(4 downto 0);
        WriteData : in std_logic_vector(31 downto 0);
        ReadData1 : out std_logic_vector(31 downto 0);
        ReadData2 : out std_logic_vector(31 downto 0)
    );
end entity RU;

architecture Behavioral of RU is

    type register_bank is array (0 to 31)
        of std_logic_vector(31 downto 0);

    signal registers : register_bank :=
        (others => (others => '0'));

begin

    -- Escritura sincronizada con el reloj
    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                registers <= (others => (others => '0'));

            elsif RegWrite = '1' then
                if unsigned(rd) /= 0 then
                    registers(to_integer(unsigned(rd)))
                        <= WriteData;
                end if;
            end if;
        end if;
    end process;

    -- Dos puertos de lectura combinacional
    ReadData1 <= (others => '0')
        when rs1 = "00000"
        else registers(to_integer(unsigned(rs1)));

    ReadData2 <= (others => '0')
        when rs2 = "00000"
        else registers(to_integer(unsigned(rs2)));

end architecture Behavioral;
