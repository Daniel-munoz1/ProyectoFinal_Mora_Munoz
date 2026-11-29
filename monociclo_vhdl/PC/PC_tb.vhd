
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity PC_tb is
end entity PC_tb;

architecture testbench of PC_tb is
    signal clk    : std_logic := '0';
    signal reset  : std_logic := '0';
    signal PC_in  : std_logic_vector(31 downto 0)
        := (others => '0');
    signal PC_out : std_logic_vector(31 downto 0);

    constant CLK_PERIOD : time := 20 ns;
    signal sim_done : boolean := false;
begin

    uut: entity work.PC
        port map (
            clk    => clk,
            reset  => reset,
            PC_in  => PC_in,
            PC_out => PC_out
        );

    -- Generacion del reloj
    clk_gen: process
    begin
        while not sim_done loop
            clk <= '0';
            wait for CLK_PERIOD / 2;
            clk <= '1';
            wait for CLK_PERIOD / 2;
        end loop;
        wait;
    end process;

    stim_proc: process
    begin
        -- Prueba 1: reinicio inicial
        reset <= '1';
        PC_in <= x"00000040";
        wait for CLK_PERIOD;
        assert PC_out = x"00000000"
            report "Error en reset inicial"
            severity failure;

        -- Prueba 2: carga secuencial
        reset <= '0';
        PC_in <= x"00000004";
        wait for CLK_PERIOD;
        assert PC_out = x"00000004"
            report "Error en carga secuencial"
            severity failure;

        -- Prueba 3: salto hacia adelante
        PC_in <= x"00000020";
        wait for CLK_PERIOD;
        assert PC_out = x"00000020"
            report "Error en salto adelante"
            severity failure;

        -- Prueba 4: salto hacia atras
        PC_in <= x"00000008";
        wait for CLK_PERIOD;
        assert PC_out = x"00000008"
            report "Error en salto atras"
            severity failure;

        -- Prueba 5: reset durante operacion
        reset <= '1';
        PC_in <= x"00000080";
        wait for CLK_PERIOD;
        assert PC_out = x"00000000"
            report "Error en reset durante operacion"
            severity failure;

        -- Prueba 6: recuperacion tras reset
        reset <= '0';
        PC_in <= x"0000000C";
        wait for CLK_PERIOD;
        assert PC_out = x"0000000C"
            report "Error en recuperacion"
            severity failure;

        report "PC: las 6 pruebas finalizaron correctamente"
            severity note;

        sim_done <= true;
        wait;
    end process;

end architecture testbench;

