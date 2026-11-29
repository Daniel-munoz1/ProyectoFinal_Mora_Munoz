
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity BU_tb is
end entity BU_tb;

architecture testbench of BU_tb is
    signal A : std_logic_vector(31 downto 0)
        := (others => '0');
    signal B : std_logic_vector(31 downto 0)
        := (others => '0');
    signal BrOp : std_logic_vector(4 downto 0)
        := (others => '0');
    signal NextPCSrc : std_logic;

begin
    uut: entity work.BU
        port map (
            A => A,
            B => B,
            BrOp => BrOp,
            NextPCSrc => NextPCSrc
        );

    stim_proc: process
        procedure probar(
            constant num : in integer;
            constant valor_a : in integer;
            constant valor_b : in integer;
            constant operacion : in std_logic_vector(4 downto 0);
            constant esperado : in std_logic
        ) is
        begin
            A <= std_logic_vector(to_signed(valor_a, 32));
            B <= std_logic_vector(to_signed(valor_b, 32));
            BrOp <= operacion;

            wait for 10 ns;

            assert NextPCSrc = esperado
                report "Error en prueba " & integer'image(num)
                severity failure;
        end procedure;

    begin
        -- Prueba 1: secuencial
        probar(1, 10, 10, "00000", '0');

        -- Prueba 2: JAL
        probar(2, 0, 0, "11111", '1');

        -- Prueba 3: BEQ verdadero
        probar(3, 42, 42, "01000", '1');

        -- Prueba 4: BEQ falso
        probar(4, 42, 43, "01000", '0');

        -- Prueba 5: BNE verdadero
        probar(5, 10, 20, "01001", '1');

        -- Prueba 6: BNE falso
        probar(6, 10, 10, "01001", '0');

        -- Prueba 7: BLT con signo verdadero
        probar(7, -10, 5, "01100", '1');

        -- Prueba 8: BLT con signo falso
        probar(8, 10, -5, "01100", '0');

        -- Prueba 9: BGE con signo verdadero
        probar(9, 5, -10, "01101", '1');

        -- Prueba 10: BGE con igualdad
        probar(10, 5, 5, "01101", '1');

        -- Prueba 11: BGE falso
        probar(11, -10, 5, "01101", '0');

        -- Prueba 12: BLTU verdadero
        probar(12, 5, 100, "01110", '1');

        -- Prueba 13: BLTU falso
        probar(13, -1, 1, "01110", '0');

        -- Prueba 14: BGEU verdadero
        probar(14, 100, 5, "01111", '1');

        -- Prueba 15: BGEU falso
        probar(15, 5, 100, "01111", '0');

        -- Prueba 16: codigo desconocido
        probar(16, 0, 0, "10101", '0');

        report "BU: las 16 pruebas finalizaron correctamente"
            severity note;

        wait;
    end process;
end architecture testbench;
