
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use STD.TEXTIO.ALL;

entity IM is
    generic (
        INIT_FILE : string := "IM/instructions.txt"
    );
    port (
        PC    : in  std_logic_vector(31 downto 0);
        Instr : out std_logic_vector(31 downto 0)
    );
end entity IM;

architecture Behavioral of IM is

    type memory_type is array (0 to 255)
        of std_logic_vector(7 downto 0);

    impure function load_memory(file_name : string)
        return memory_type is

        file instruction_file : text;
        variable file_status : file_open_status;
        variable current_line : line;
        variable byte_value : bit_vector(7 downto 0);
        variable memory_data : memory_type :=
            (others => (others => '0'));
        variable index : integer := 0;

    begin
        file_open(file_status, instruction_file,
                  file_name, read_mode);

        assert file_status = open_ok
            report "IM: no se pudo abrir " & file_name
            severity failure;

        if file_status = open_ok then
            while not endfile(instruction_file)
                  and index < 256 loop

                readline(instruction_file, current_line);
                read(current_line, byte_value);

                memory_data(index) :=
                    to_stdlogicvector(byte_value);

                index := index + 1;
            end loop;

            file_close(instruction_file);
        end if;

        return memory_data;
    end function;

    signal memory_rom : memory_type :=
        load_memory(INIT_FILE);

begin

    process(PC, memory_rom)
        variable address_value : unsigned(31 downto 0);
        variable address_index : integer;
    begin
        address_value := unsigned(PC);

        if address_value <= to_unsigned(252, 32)
           and PC(1 downto 0) = "00" then

            address_index := to_integer(address_value);

            Instr <=
                memory_rom(address_index) &
                memory_rom(address_index + 1) &
                memory_rom(address_index + 2) &
                memory_rom(address_index + 3);
        else
            Instr <= (others => '0');
        end if;
    end process;

end architecture Behavioral;
