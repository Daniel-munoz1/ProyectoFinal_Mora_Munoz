
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity DM_tb is
end entity DM_tb;

architecture testbench of DM_tb is

    signal Address : std_logic_vector(31 downto 0)
        := (others => '0');

    signal DataWr : std_logic_vector(31 downto 0)
        := (others => '0');

    signal DMWr : std_logic := '0';

    signal DMCtrl : std_logic_vector(2 downto 0)
        := "000";

    signal DataRd : std_logic_vector(31 downto 0);

begin

    uut: entity work.DM
        port map (
            Address => Address,
            DataWr  => DataWr,
            DMWr    => DMWr,
            DMCtrl  => DMCtrl,
            DataRd  => DataRd
        );

    stim_proc: process
    begin

        -- Prueba 1: SW y LW en direccion 0
        DMWr <= '1';
        DMCtrl <= "010";
        Address <= x"00000000";
        DataWr <= x"DEADBEEF";
        wait for 10 ns;

        DMWr <= '0';
        wait for 10 ns;

        assert DataRd = x"DEADBEEF"
            report "Error prueba 1: SW/LW dir 0"
            severity failure;

        -- Prueba 2: SW y LW en direccion 4
        DMWr <= '1';
        DMCtrl <= "010";
        Address <= x"00000004";
        DataWr <= x"12345678";
        wait for 10 ns;

        DMWr <= '0';
        wait for 10 ns;

        assert DataRd = x"12345678"
            report "Error prueba 2: SW/LW dir 4"
            severity failure;

        -- Prueba 3: SH y LH negativo
        DMWr <= '1';
        DMCtrl <= "001";
        Address <= x"00000010";
        DataWr <= x"0000FF80";
        wait for 10 ns;

        DMWr <= '0';
        wait for 10 ns;

        assert DataRd = x"FFFFFF80"
            report "Error prueba 3: LH negativo"
            severity failure;

        -- Prueba 4: LHU sin signo
        DMCtrl <= "101";
        wait for 10 ns;

        assert DataRd = x"0000FF80"
            report "Error prueba 4: LHU"
            severity failure;

        -- Prueba 5: SH y LH positivo
        DMWr <= '1';
        DMCtrl <= "001";
        Address <= x"00000014";
        DataWr <= x"0000007F";
        wait for 10 ns;

        DMWr <= '0';
        wait for 10 ns;

        assert DataRd = x"0000007F"
            report "Error prueba 5: LH positivo"
            severity failure;

        -- Prueba 6: SB y LB negativo
        DMWr <= '1';
        DMCtrl <= "000";
        Address <= x"00000020";
        DataWr <= x"00000080";
        wait for 10 ns;

        DMWr <= '0';
        wait for 10 ns;

        assert DataRd = x"FFFFFF80"
            report "Error prueba 6: LB negativo"
            severity failure;

        -- Prueba 7: LBU sin signo
        DMCtrl <= "100";
        wait for 10 ns;

        assert DataRd = x"00000080"
            report "Error prueba 7: LBU"
            severity failure;

        -- Prueba 8: SB y LB positivo
        DMWr <= '1';
        DMCtrl <= "000";
        Address <= x"00000021";
        DataWr <= x"0000007F";
        wait for 10 ns;

        DMWr <= '0';
        wait for 10 ns;

        assert DataRd = x"0000007F"
            report "Error prueba 8: LB positivo"
            severity failure;

        -- Prueba 9: LBU positivo
        DMCtrl <= "100";
        wait for 10 ns;

        assert DataRd = x"0000007F"
            report "Error prueba 9: LBU positivo"
            severity failure;

        -- Prueba 10: Integridad de la memoria
        DMWr <= '0';
        DMCtrl <= "010";
        Address <= x"00000000";
        wait for 10 ns;

        assert DataRd = x"DEADBEEF"
            report "Error prueba 10: Integridad"
            severity failure;

        -- Prueba 11: Sobrescritura de un byte
        DMWr <= '1';
        DMCtrl <= "000";
        Address <= x"00000040";
        DataWr <= x"000000AA";
        wait for 10 ns;

        DataWr <= x"000000BB";
        wait for 10 ns;

        DMWr <= '0';
        DMCtrl <= "100";
        wait for 10 ns;

        assert DataRd = x"000000BB"
            report "Error prueba 11: Sobrescritura"
            severity failure;

        -- Almacenar palabra para probar Little-Endian
        DMWr <= '1';
        DMCtrl <= "010";
        Address <= x"00000050";
        DataWr <= x"11223344";
        wait for 10 ns;

        -- Prueba 12: Primer byte
        DMWr <= '0';
        DMCtrl <= "100";
        wait for 10 ns;

        assert DataRd = x"00000044"
            report "Error prueba 12: Byte 0"
            severity failure;

        -- Prueba 13: Segundo byte
        Address <= x"00000051";
        wait for 10 ns;

        assert DataRd = x"00000033"
            report "Error prueba 13: Byte 1"
            severity failure;

        -- Prueba 14: Tercer byte
        Address <= x"00000052";
        wait for 10 ns;

        assert DataRd = x"00000022"
            report "Error prueba 14: Byte 2"
            severity failure;

        -- Prueba 15: Cuarto byte
        Address <= x"00000053";
        wait for 10 ns;

        assert DataRd = x"00000011"
            report "Error prueba 15: Byte 3"
            severity failure;

        report "DM: las 15 pruebas finalizaron correctamente"
            severity note;

        wait;

    end process;

end architecture testbench;
