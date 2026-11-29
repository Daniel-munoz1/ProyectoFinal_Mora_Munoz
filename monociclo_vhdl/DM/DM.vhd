
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity DM is
    port (
        Address : in  std_logic_vector(31 downto 0);
        DataWr  : in  std_logic_vector(31 downto 0);
        DMWr    : in  std_logic;
        DMCtrl  : in  std_logic_vector(2 downto 0);
        DataRd  : out std_logic_vector(31 downto 0)
    );
end entity DM;

architecture Behavioral of DM is

    -- Memoria de 256 bytes
    type mem_type is array (0 to 255)
        of std_logic_vector(7 downto 0);

    shared variable data_mem : mem_type :=
        (others => (others => '0'));

begin

    mem_access: process(Address, DataWr, DMWr, DMCtrl)

        variable addr_int : integer;
        variable byte_val : std_logic_vector(7 downto 0);
        variable half_val : std_logic_vector(15 downto 0);
        variable word_val : std_logic_vector(31 downto 0);

    begin

        -- Proteccion contra direcciones indefinidas
        if Is_X(Address(7 downto 0)) then
            addr_int := 0;
        else
            addr_int := to_integer(
                unsigned(Address(7 downto 0)));
        end if;

        -- Operaciones de escritura
        if DMWr = '1' then

            case DMCtrl is

                -- SB: almacenar un byte
                when "000" =>
                    data_mem(addr_int) :=
                        DataWr(7 downto 0);

                -- SH: almacenar media palabra
                when "001" =>
                    data_mem(addr_int) :=
                        DataWr(7 downto 0);
                    data_mem(addr_int + 1) :=
                        DataWr(15 downto 8);

                -- SW: almacenar una palabra
                when "010" =>
                    data_mem(addr_int) :=
                        DataWr(7 downto 0);
                    data_mem(addr_int + 1) :=
                        DataWr(15 downto 8);
                    data_mem(addr_int + 2) :=
                        DataWr(23 downto 16);
                    data_mem(addr_int + 3) :=
                        DataWr(31 downto 24);

                when others =>
                    null;

            end case;

        end if;

        -- Valor por defecto
        DataRd <= (others => '0');

        -- Operaciones de lectura
        if DMWr = '0' then

            case DMCtrl is

                -- LB: byte con signo
                when "000" =>
                    byte_val := data_mem(addr_int);
                    DataRd <= std_logic_vector(
                        resize(signed(byte_val), 32));

                -- LH: media palabra con signo
                when "001" =>
                    half_val :=
                        data_mem(addr_int + 1) &
                        data_mem(addr_int);

                    DataRd <= std_logic_vector(
                        resize(signed(half_val), 32));

                -- LW: palabra completa
                when "010" =>
                    word_val :=
                        data_mem(addr_int + 3) &
                        data_mem(addr_int + 2) &
                        data_mem(addr_int + 1) &
                        data_mem(addr_int);

                    DataRd <= word_val;

                -- LBU: byte sin signo
                when "100" =>
                    byte_val := data_mem(addr_int);
                    DataRd <= x"000000" & byte_val;

                -- LHU: media palabra sin signo
                when "101" =>
                    half_val :=
                        data_mem(addr_int + 1) &
                        data_mem(addr_int);

                    DataRd <= x"0000" & half_val;

                when others =>
                    DataRd <= (others => '0');

            end case;

        end if;

    end process;

end architecture Behavioral;
