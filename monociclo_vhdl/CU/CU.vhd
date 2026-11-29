
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity CU is
    port (
        Opcode      : in  std_logic_vector(6 downto 0);
        Function3   : in  std_logic_vector(2 downto 0);
        Function7   : in  std_logic_vector(6 downto 0);

        ImmSrc      : out std_logic_vector(2 downto 0);
        ALUASrc     : out std_logic;
        ALUBSrc     : out std_logic;
        RUWr        : out std_logic;
        BrOp        : out std_logic_vector(4 downto 0);
        ALUOp       : out std_logic_vector(3 downto 0);
        DMWr        : out std_logic;
        DMCtrl      : out std_logic_vector(2 downto 0);
        RUDataWrSrc : out std_logic_vector(1 downto 0)
    );
end entity CU;

architecture Behavioral of CU is
begin

    process(Opcode, Function3, Function7)
    begin

        -- Valores por defecto
        ImmSrc      <= "000";
        ALUASrc     <= '0';
        ALUBSrc     <= '0';
        RUWr        <= '0';
        BrOp        <= "00000";
        ALUOp       <= "0000";
        DMWr        <= '0';
        DMCtrl      <= "000";
        RUDataWrSrc <= "00";

        case Opcode is

            -- Tipo R: registro-registro
            when "0110011" =>
                RUWr  <= '1';
                ALUOp <= Function7(5) & Function3;

            -- Tipo I: registro-inmediato
            when "0010011" =>
                ImmSrc  <= "000";
                ALUBSrc <= '1';
                RUWr    <= '1';

                if Function3 = "001" or
                   Function3 = "101" then
                    ALUOp <= Function7(5) & Function3;
                else
                    ALUOp <= '0' & Function3;
                end if;

            -- Load: LB, LH, LW, LBU, LHU
            when "0000011" =>
                ImmSrc      <= "000";
                ALUBSrc     <= '1';
                RUWr        <= '1';
                ALUOp       <= "0000";
                DMCtrl      <= Function3;
                RUDataWrSrc <= "01";

            -- Store: SB, SH, SW
            when "0100011" =>
                ImmSrc  <= "001";
                ALUBSrc <= '1';
                ALUOp   <= "0000";
                DMWr    <= '1';
                DMCtrl  <= Function3;

            -- Branch: saltos condicionales
            when "1100011" =>
                ImmSrc  <= "010";
                ALUASrc <= '1';
                ALUBSrc <= '1';
                BrOp    <= "01" & Function3;
                ALUOp   <= "0000";

            -- JAL: salto incondicional
            when "1101111" =>
                ImmSrc      <= "100";
                ALUASrc     <= '1';
                ALUBSrc     <= '1';
                RUWr        <= '1';
                BrOp        <= "11111";
                ALUOp       <= "0000";
                RUDataWrSrc <= "10";

            -- LUI: inmediato superior
            when "0110111" =>
                ImmSrc      <= "011";
                ALUBSrc     <= '1';
                RUWr        <= '1';
                ALUOp       <= "0000";
                RUDataWrSrc <= "00";

            -- Opcode desconocido
            when others =>
                null;

        end case;

    end process;

end architecture Behavioral;
