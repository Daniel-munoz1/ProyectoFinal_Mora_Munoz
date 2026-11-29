
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity MuxPC_tb is
end entity MuxPC_tb;

architecture testbench of MuxPC_tb is

    signal PC_4      : std_logic_vector(31 downto 0)
        := (others => '0');
    signal AluJump   : std_logic_vector(31 downto 0)
        := (others => '0');
    signal NextPCSrc : std_logic := '0';
    signal NextPC    : std_logic_vector(31 downto 0);

begin

    uut: entity work.MuxPC
        port map (
            PC_4      => PC_4,
            AluJump   => AluJump,
            NextPCSrc => NextPCSrc,
            NextPC    => NextPC
        );

    stim_proc: process
    begin

        -- Prueba 1: avance desde la direccion cero
        PC_4 <= x"00000000";
        AluJump <= x"00000040";
        NextPCSrc <= '0';
        wait for 10 ns;

        assert NextPC = x"00000004"
            report "Error en avance inicial"
            severity failure;

        -- Prueba 2: avance secuencial desde PC=8
        PC_4 <= x"00000008";
        wait for 10 ns;

        assert NextPC = x"0000000C"
            report "Error en avance secuencial"
            severity failure;

        -- Prueba 3: salto hacia adelante
        AluJump <= x"00002000";
        NextPCSrc <= '1';
        wait for 10 ns;

        assert NextPC = x"00002000"
            report "Error en salto adelante"
            severity failure;

        -- Prueba 4: salto hacia atras
        AluJump <= x"00000004";
        wait for 10 ns;

        assert NextPC = x"00000004"
            report "Error en salto atras"
            severity failure;

        -- Prueba 5: regreso al flujo secuencial
        PC_4 <= x"00000010";
        NextPCSrc <= '0';
        wait for 10 ns;

        assert NextPC = x"00000014"
            report "Error al regresar al flujo secuencial"
            severity failure;

        -- Prueba 6: desbordamiento de 32 bits
        PC_4 <= x"FFFFFFFC";
        wait for 10 ns;

        assert NextPC = x"00000000"
            report "Error en desbordamiento de 32 bits"
            severity failure;

        report "MuxPC: las 6 pruebas finalizaron correctamente"
            severity note;

        wait;
    end process;

end architecture testbench;

