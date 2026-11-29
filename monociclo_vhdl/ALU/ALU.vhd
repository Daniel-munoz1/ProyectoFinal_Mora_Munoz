
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity ALU is
    port (
        A     : in  std_logic_vector(31 downto 0);
        B     : in  std_logic_vector(31 downto 0);
        ALUop : in  std_logic_vector(3 downto 0);
        ALUS  : out std_logic_vector(31 downto 0)
    );
end entity ALU;

architecture Behavioral of ALU is

    -- Cantidad de posiciones para desplazamientos
    signal shamt : natural range 0 to 31;

begin

    -- Proceso auxiliar para obtener shamt
    shamt_calc: process(B)
    begin
        if Is_X(B(4 downto 0)) then
            shamt <= 0;
        else
            shamt <= to_integer(unsigned(B(4 downto 0)));
        end if;
    end process;

    -- Proceso principal de la ALU
    alu_proc: process(A, B, ALUop, shamt)
    begin

        -- Valor predeterminado
        ALUS <= (others => '0');

        case ALUop is

            -- Suma
            when "0000" =>
                ALUS <= std_logic_vector(
                    unsigned(A) + unsigned(B));

            -- Resta
            when "1000" =>
                ALUS <= std_logic_vector(
                    unsigned(A) - unsigned(B));

            -- AND
            when "0111" =>
                ALUS <= A and B;

            -- OR
            when "0110" =>
                ALUS <= A or B;

            -- XOR
            when "0100" =>
                ALUS <= A xor B;

            -- Desplazamiento a la izquierda
            when "0001" =>
                ALUS <= std_logic_vector(
                    shift_left(unsigned(A), shamt));

            -- Desplazamiento logico a la derecha
            when "0101" =>
                ALUS <= std_logic_vector(
                    shift_right(unsigned(A), shamt));

            -- Desplazamiento aritmetico a la derecha
            when "1101" =>
                ALUS <= std_logic_vector(
                    shift_right(signed(A), shamt));

            -- Comparacion con signo
            when "0010" =>
                if signed(A) < signed(B) then
                    ALUS <= (0 => '1', others => '0');
                else
                    ALUS <= (others => '0');
                end if;

            -- Comparacion sin signo
            when "0011" =>
                if unsigned(A) < unsigned(B) then
                    ALUS <= (0 => '1', others => '0');
                else
                    ALUS <= (others => '0');
                end if;

            -- Operacion desconocida
            when others =>
                ALUS <= (others => '0');

        end case;
    end process;

end architecture Behavioral;
