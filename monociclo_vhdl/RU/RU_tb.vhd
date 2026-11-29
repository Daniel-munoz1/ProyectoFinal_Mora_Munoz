
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity RU_tb is
end entity RU_tb;

architecture testbench of RU_tb is

    signal clk : std_logic := '0';
    signal reset : std_logic := '0';
    signal RegWrite : std_logic := '0';

    signal rs1 : std_logic_vector(4 downto 0)
        := (others => '0');
    signal rs2 : std_logic_vector(4 downto 0)
        := (others => '0');
    signal rd : std_logic_vector(4 downto 0)
        := (others => '0');

    signal WriteData : std_logic_vector(31 downto 0)
        := (others => '0');

    signal ReadData1 : std_logic_vector(31 downto 0);
    signal ReadData2 : std_logic_vector(31 downto 0);

    signal sim_done : boolean := false;

begin

    uut: entity work.RU
        port map (
            clk => clk,
            reset => reset,
            RegWrite => RegWrite,
            rs1 => rs1,
            rs2 => rs2,
            rd => rd,
            WriteData => WriteData,
            ReadData1 => ReadData1,
            ReadData2 => ReadData2
        );

    -- Reloj de 20 ns
    clock_process: process
    begin
        while not sim_done loop
            clk <= '0';
            wait for 10 ns;
            clk <= '1';
            wait for 10 ns;
        end loop;
        wait;
    end process;

    stimulus: process
    begin

        -- Prueba 1: estado inicial
        wait for 2 ns;
        rs1 <= "00001";
        rs2 <= "00010";
        wait for 1 ns;

        assert ReadData1 = x"00000000"
           and ReadData2 = x"00000000"
            report "Error: estado inicial"
            severity failure;

        -- Prueba 2: escribir 5 en x1
        rd <= "00001";
        WriteData <= x"00000005";
        RegWrite <= '1';
        wait until rising_edge(clk);
        wait for 1 ns;
        RegWrite <= '0';

        assert ReadData1 = x"00000005"
            report "Error: escritura en x1"
            severity failure;

        -- Prueba 3: escribir 7 en x2
        wait until falling_edge(clk);
        rd <= "00010";
        WriteData <= x"00000007";
        RegWrite <= '1';
        wait until rising_edge(clk);
        wait for 1 ns;
        RegWrite <= '0';

        assert ReadData2 = x"00000007"
            report "Error: escritura en x2"
            severity failure;

        -- Prueba 4: leer dos registros
        assert ReadData1 = x"00000005"
           and ReadData2 = x"00000007"
            report "Error: lectura simultanea"
            severity failure;

        -- Prueba 5: proteger x0
        wait until falling_edge(clk);
        rd <= "00000";
        WriteData <= x"FFFFFFFF";
        RegWrite <= '1';
        rs1 <= "00000";
        wait until rising_edge(clk);
        wait for 1 ns;
        RegWrite <= '0';

        assert ReadData1 = x"00000000"
            report "Error: x0 fue modificado"
            severity failure;

        -- Prueba 6: escritura deshabilitada
        wait until falling_edge(clk);
        rd <= "00001";
        WriteData <= x"00000063";
        RegWrite <= '0';
        rs1 <= "00001";
        wait until rising_edge(clk);
        wait for 1 ns;

        assert ReadData1 = x"00000005"
            report "Error: escritura sin habilitacion"
            severity failure;

        -- Prueba 7: registro x31
        wait until falling_edge(clk);
        rd <= "11111";
        rs2 <= "11111";
        WriteData <= x"12345678";
        RegWrite <= '1';
        wait until rising_edge(clk);
        wait for 1 ns;
        RegWrite <= '0';

        assert ReadData2 = x"12345678"
            report "Error: registro x31"
            severity failure;

        -- Prueba 8: reset sincrono
        wait until falling_edge(clk);
        reset <= '1';
        wait until rising_edge(clk);
        wait for 1 ns;
        reset <= '0';

        assert ReadData1 = x"00000000"
           and ReadData2 = x"00000000"
            report "Error: reset"
            severity failure;

        report "RU: las 8 pruebas finalizaron correctamente"
            severity note;

        sim_done <= true;
        wait;
    end process;

end architecture testbench;

