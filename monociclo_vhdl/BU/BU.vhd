
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity BU is
    port (
        A         : in  std_logic_vector(31 downto 0);
        B         : in  std_logic_vector(31 downto 0);
        BrOp      : in  std_logic_vector(4 downto 0);
        NextPCSrc : out std_logic
    );
end entity BU;

architecture Behavioral of BU is
begin
    process(A, B, BrOp)
    begin
        case BrOp is
            -- Ejecucion secuencial
            when "00000" =>
                NextPCSrc <= '0';

            -- JAL: salto incondicional
            when "11111" =>
                NextPCSrc <= '1';

            -- BEQ: iguales
            when "01000" =>
                if A = B then
                    NextPCSrc <= '1';
                else
                    NextPCSrc <= '0';
                end if;

            -- BNE: diferentes
            when "01001" =>
                if A /= B then
                    NextPCSrc <= '1';
                else
                    NextPCSrc <= '0';
                end if;

            -- BLT: menor con signo
            when "01100" =>
                if signed(A) < signed(B) then
                    NextPCSrc <= '1';
                else
                    NextPCSrc <= '0';
                end if;

            -- BGE: mayor o igual con signo
            when "01101" =>
                if signed(A) >= signed(B) then
                    NextPCSrc <= '1';
                else
                    NextPCSrc <= '0';
                end if;

            -- BLTU: menor sin signo
            when "01110" =>
                if unsigned(A) < unsigned(B) then
                    NextPCSrc <= '1';
                else
                    NextPCSrc <= '0';
                end if;

            -- BGEU: mayor o igual sin signo
            when "01111" =>
                if unsigned(A) >= unsigned(B) then
                    NextPCSrc <= '1';
                else
                    NextPCSrc <= '0';
                end if;

            -- Operacion no reconocida
            when others =>
                NextPCSrc <= '0';
        end case;
    end process;
end architecture Behavioral;
