
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use STD.TEXTIO.ALL;

entity monociclo_tb is
end entity monociclo_tb;

architecture Behavioral of monociclo_tb is

    constant CLK_PERIOD : time := 50 ns;

    signal clk_tb : std_logic := '0';
    signal reset_tb : std_logic := '1';

    signal dbg_pc :
        std_logic_vector(31 downto 0);

    signal dbg_instr :
        std_logic_vector(31 downto 0);

    signal finished : boolean := false;

begin

    -- Instancia del procesador completo
    uut: entity work.monociclo
        port map (
            clk       => clk_tb,
            reset     => reset_tb,
            dbg_pc    => dbg_pc,
            dbg_instr => dbg_instr
        );

    -- Generacion del reloj
    clk_process: process
    begin

        while not finished loop

            clk_tb <= '1';
            wait for CLK_PERIOD / 2;

            clk_tb <= '0';
            wait for CLK_PERIOD / 2;

        end loop;

        wait;

    end process;

    -- Proceso de simulacion
    stim_process: process

        variable l : line;

    begin

        report "=== Inicio simulacion RISC-V ==="
            severity note;

        -- Reset inicial
        reset_tb <= '1';
        wait for CLK_PERIOD;

        reset_tb <= '0';

        -- Ejecucion de 14 ciclos
        for i in 0 to 13 loop

            wait for CLK_PERIOD;

            write(l, string'("Ciclo "));
            write(l, i + 1);

            write(l, string'(" | PC = 0x"));

            if Is_X(dbg_pc) then
                write(l, string'("XXXXXXXX"));
            else
                write(l, to_hstring(dbg_pc));
            end if;

            write(l, string'(" | IR = 0x"));

            if Is_X(dbg_instr) then
                write(l, string'("XXXXXXXX"));
            else
                write(l, to_hstring(dbg_instr));
            end if;

            write(l, string'(" | Opcode = 0x"));

            if Is_X(dbg_instr(6 downto 0)) then
                write(l, string'("XX"));
            else
                write(l,
                    to_hstring(
                        '0' & dbg_instr(6 downto 0)
                    )
                );
            end if;

            writeline(output, l);

        end loop;

        report "=== Fin ===" severity note;

        finished <= true;

        wait;

    end process;

end architecture Behavioral;
