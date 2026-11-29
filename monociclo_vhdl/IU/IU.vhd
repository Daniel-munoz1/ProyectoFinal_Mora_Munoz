
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity IU is
    port (
        Instr  : in  std_logic_vector(31 downto 0);
        ImmSrc : in  std_logic_vector(2 downto 0);
        ImmExt : out std_logic_vector(31 downto 0)
    );
end entity IU;

architecture Behavioral of IU is
begin

    process(Instr, ImmSrc)
        variable imm12 : std_logic_vector(11 downto 0);
        variable imm13 : std_logic_vector(12 downto 0);
        variable imm21 : std_logic_vector(20 downto 0);
    begin
        imm12 := (others => '0');
        imm13 := (others => '0');
        imm21 := (others => '0');
        ImmExt <= (others => '0');

        case ImmSrc is

            -- Formato I: ADDI, LW, etc.
            when "000" =>
                imm12 := Instr(31 downto 20);
                ImmExt <= std_logic_vector(
                    resize(signed(imm12), 32));

            -- Formato S: SB, SH, SW
            when "001" =>
                imm12 := Instr(31 downto 25) &
                         Instr(11 downto 7);
                ImmExt <= std_logic_vector(
                    resize(signed(imm12), 32));

            -- Formato B: BEQ, BNE, etc.
            when "010" =>
                imm13 := Instr(31) &
                         Instr(7) &
                         Instr(30 downto 25) &
                         Instr(11 downto 8) & '0';
                ImmExt <= std_logic_vector(
                    resize(signed(imm13), 32));

            -- Formato U: LUI
            when "011" =>
                ImmExt <= Instr(31 downto 12) &
                          x"000";

            -- Formato J: JAL
            when "100" =>
                imm21 := Instr(31) &
                         Instr(19 downto 12) &
                         Instr(20) &
                         Instr(30 downto 21) & '0';
                ImmExt <= std_logic_vector(
                    resize(signed(imm21), 32));

            -- Codigo de formato no reconocido
            when others =>
                ImmExt <= (others => '0');

        end case;
    end process;

end architecture Behavioral;
