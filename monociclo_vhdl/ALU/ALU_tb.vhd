
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity ALU_tb is
end entity ALU_tb;

architecture testbench of ALU_tb is

    signal A : std_logic_vector(31 downto 0)
        := (others => '0');
    signal B : std_logic_vector(31 downto 0)
        := (others => '0');
    signal ALUop : std_logic_vector(3 downto 0)
        := (others => '0');
    signal ALUS : std_logic_vector(31 downto 0);

begin

    uut: entity work.ALU
        port map (
            A => A,
            B => B,
            ALUop => ALUop,
            ALUS => ALUS
        );

    stimulus: process
    begin

        -- Prueba 1: ADD 10 + 20 = 30
        A <= x"0000000A";
        B <= x"00000014";
        ALUop <= "0000";
        wait for 10 ns;
        assert ALUS = x"0000001E"
            report "Error prueba 1: ADD"
            severity failure;

        -- Prueba 2: SUB 50 - 15 = 35
        A <= x"00000032";
        B <= x"0000000F";
        ALUop <= "1000";
        wait for 10 ns;
        assert ALUS = x"00000023"
            report "Error prueba 2: SUB"
            severity failure;

        -- Prueba 3: AND
        A <= x"FF00FF00";
        B <= x"0F0F0F0F";
        ALUop <= "0111";
        wait for 10 ns;
        assert ALUS = x"0F000F00"
            report "Error prueba 3: AND"
            severity failure;

        -- Prueba 4: OR
        ALUop <= "0110";
        wait for 10 ns;
        assert ALUS = x"FF0FFF0F"
            report "Error prueba 4: OR"
            severity failure;

        -- Prueba 5: XOR
        ALUop <= "0100";
        wait for 10 ns;
        assert ALUS = x"F00FF00F"
            report "Error prueba 5: XOR"
            severity failure;

        -- Prueba 6: SLL 1 << 4 = 16
        A <= x"00000001";
        B <= x"00000004";
        ALUop <= "0001";
        wait for 10 ns;
        assert ALUS = x"00000010"
            report "Error prueba 6: SLL"
            severity failure;

        -- Prueba 7: SRL 256 >> 3 = 32
        A <= x"00000100";
        B <= x"00000003";
        ALUop <= "0101";
        wait for 10 ns;
        assert ALUS = x"00000020"
            report "Error prueba 7: SRL"
            severity failure;

        -- Prueba 8: SRA -128 >> 2 = -32
        A <= x"FFFFFF80";
        B <= x"00000002";
        ALUop <= "1101";
        wait for 10 ns;
        assert ALUS = x"FFFFFFE0"
            report "Error prueba 8: SRA"
            severity failure;

        -- Prueba 9: SLT -5 < 3
        A <= x"FFFFFFFB";
        B <= x"00000003";
        ALUop <= "0010";
        wait for 10 ns;
        assert ALUS = x"00000001"
            report "Error prueba 9: SLT"
            severity failure;

        -- Prueba 10: SLTU 5 < 10
        A <= x"00000005";
        B <= x"0000000A";
        ALUop <= "0011";
        wait for 10 ns;
        assert ALUS = x"00000001"
            report "Error prueba 10: SLTU"
            severity failure;

        -- Prueba 11: SLT 3 < -5 es falso
        A <= x"00000003";
        B <= x"FFFFFFFB";
        ALUop <= "0010";
        wait for 10 ns;
        assert ALUS = x"00000000"
            report "Error prueba 11: SLT falso"
            severity failure;

        -- Prueba 12: SLTU 10 < 5 es falso
        A <= x"0000000A";
        B <= x"00000005";
        ALUop <= "0011";
        wait for 10 ns;
        assert ALUS = x"00000000"
            report "Error prueba 12: SLTU falso"
            severity failure;

        -- Prueba 13: SLT -1 < 1
        A <= x"FFFFFFFF";
        B <= x"00000001";
        ALUop <= "0010";
        wait for 10 ns;
        assert ALUS = x"00000001"
            report "Error prueba 13: SLT con signo"
            severity failure;

        -- Prueba 14: SLTU 0xFFFFFFFF < 1
        -- Es falso al comparar sin signo
        ALUop <= "0011";
        wait for 10 ns;
        assert ALUS = x"00000000"
            report "Error prueba 14: SLTU sin signo"
            severity failure;

        -- Prueba 15: operacion desconocida
        ALUop <= "1111";
        wait for 10 ns;
        assert ALUS = x"00000000"
            report "Error prueba 15: operacion desconocida"
            severity failure;

        report "ALU: las 15 pruebas finalizaron correctamente"
            severity note;

        wait;
    end process;

end architecture testbench;
