
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity IU_tb is
end entity IU_tb;

architecture testbench of IU_tb is

    signal Instr : std_logic_vector(31 downto 0)
        := (others => '0');
    signal ImmSrc : std_logic_vector(2 downto 0)
        := (others => '0');
    signal ImmExt : std_logic_vector(31 downto 0);

begin

    uut: entity work.IU
        port map (
            Instr  => Instr,
            ImmSrc => ImmSrc,
            ImmExt => ImmExt
        );

    stimulus: process
    begin

        -- Prueba 1: I positivo, ADDI x1,x0,5
        Instr <= x"00500093";
        ImmSrc <= "000";
        wait for 10 ns;

        assert ImmExt = x"00000005"
            report "Error: I positivo"
            severity failure;

        -- Prueba 2: I negativo (-1)
        Instr <= x"FFF00093";
        ImmSrc <= "000";
        wait for 10 ns;

        assert ImmExt = x"FFFFFFFF"
            report "Error: I negativo"
            severity failure;

        -- Prueba 3: S positivo, SW con offset 8
        Instr <= x"0020A423";
        ImmSrc <= "001";
        wait for 10 ns;

        assert ImmExt = x"00000008"
            report "Error: S positivo"
            severity failure;

        -- Prueba 4: S negativo, offset -4
        Instr <= x"FE20AE23";
        ImmSrc <= "001";
        wait for 10 ns;

        assert ImmExt = x"FFFFFFFC"
            report "Error: S negativo"
            severity failure;

        -- Prueba 5: B positivo, desplazamiento 8
        Instr <= x"00208463";
        ImmSrc <= "010";
        wait for 10 ns;

        assert ImmExt = x"00000008"
            report "Error: B positivo"
            severity failure;

        -- Prueba 6: B negativo, desplazamiento -4
        Instr <= x"FE208EE3";
        ImmSrc <= "010";
        wait for 10 ns;

        assert ImmExt = x"FFFFFFFC"
            report "Error: B negativo"
            severity failure;

        -- Prueba 7: U, LUI x1,0x12345
        Instr <= x"123450B7";
        ImmSrc <= "011";
        wait for 10 ns;

        assert ImmExt = x"12345000"
            report "Error: formato U"
            severity failure;

        -- Prueba 8: J positivo, desplazamiento 8
        Instr <= x"008000EF";
        ImmSrc <= "100";
        wait for 10 ns;

        assert ImmExt = x"00000008"
            report "Error: J positivo"
            severity failure;

        -- Prueba 9: J negativo, desplazamiento -4
        Instr <= x"FFDFF0EF";
        ImmSrc <= "100";
        wait for 10 ns;

        assert ImmExt = x"FFFFFFFC"
            report "Error: J negativo"
            severity failure;

        -- Prueba 10: formato no reconocido
        Instr <= x"FFFFFFFF";
        ImmSrc <= "111";
        wait for 10 ns;

        assert ImmExt = x"00000000"
            report "Error: formato desconocido"
            severity failure;

        report "IU: las 10 pruebas finalizaron correctamente"
            severity note;

        wait;
    end process;

end architecture testbench;
