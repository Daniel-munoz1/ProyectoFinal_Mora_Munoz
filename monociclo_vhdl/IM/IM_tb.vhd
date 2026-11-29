
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity IM_tb is
end entity IM_tb;

architecture testbench of IM_tb is

    signal PC : std_logic_vector(31 downto 0)
        := (others => '0');

    signal Instr : std_logic_vector(31 downto 0);

begin

    uut: entity work.IM
        port map (
            PC    => PC,
            Instr => Instr
        );

    stim_proc: process
    begin

        -- Prueba 1: primera instruccion
        PC <= x"00000000";
        wait for 10 ns;

        assert Instr = x"00500093"
            report "Error al leer ADDI x1"
            severity failure;

        -- Prueba 2: segunda instruccion
        PC <= x"00000004";
        wait for 10 ns;

        assert Instr = x"00700113"
            report "Error al leer ADDI x2"
            severity failure;

        -- Prueba 3: tercera instruccion
        PC <= x"00000008";
        wait for 10 ns;

        assert Instr = x"002081B3"
            report "Error al leer ADD x3"
            severity failure;

        -- Prueba 4: repetir lectura
        PC <= x"00000000";
        wait for 10 ns;

        assert Instr = x"00500093"
            report "Error al repetir lectura"
            severity failure;

        -- Prueba 5: direccion fuera de rango
        PC <= x"00000100";
        wait for 10 ns;

        assert Instr = x"00000000"
            report "Error en direccion fuera de rango"
            severity failure;

        -- Prueba 6: direccion no alineada
        PC <= x"00000002";
        wait for 10 ns;

        assert Instr = x"00000000"
            report "Error en direccion no alineada"
            severity failure;

        report "IM: las 6 pruebas finalizaron correctamente"
            severity note;

        wait;
    end process;

end architecture testbench;
