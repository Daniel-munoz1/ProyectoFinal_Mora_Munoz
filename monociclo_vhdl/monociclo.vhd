library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity monociclo is
    port (
        clk       : in  std_logic;
        reset     : in  std_logic;
        dbg_pc    : out std_logic_vector(31 downto 0);
        dbg_instr : out std_logic_vector(31 downto 0)
    );
end entity monociclo;

architecture Structural of monociclo is

    -- Contador de programa
    signal PC_OUT, PC_TEMP :
        std_logic_vector(31 downto 0);

    -- Instruccion actual
    signal INSTRUCTION :
        std_logic_vector(31 downto 0)
        := (others => '0');

    -- Senales de control
    signal IMM_SRC, DM_CTRL :
        std_logic_vector(2 downto 0);

    signal ALUASRC, ALUBSRC, RUWR, DM_WR :
        std_logic;

    signal BR_OP :
        std_logic_vector(4 downto 0);

    signal ALUOP :
        std_logic_vector(3 downto 0);

    signal RUDATA_WR_SRC :
        std_logic_vector(1 downto 0);

    -- Datos de los registros
    signal RU_RS1, RU_RS2 :
        std_logic_vector(31 downto 0);

    -- Operandos y resultado de la ALU
    signal INALUA, INALUB, ALURES :
        std_logic_vector(31 downto 0);

    -- Inmediato extendido
    signal IMMEXT :
        std_logic_vector(31 downto 0);

    -- Lectura de memoria
    signal DATA_RD :
        std_logic_vector(31 downto 0);

    -- Dato de escritura en registros
    signal RU_DATA_WR :
        std_logic_vector(31 downto 0);

    -- Control del siguiente PC
    signal NEXT_PC_SRC : std_logic;

begin

    -- 1. Multiplexor del PC
    U_MuxPC : entity work.MuxPC
        port map (
            PC_4      => PC_OUT,
            AluJump   => ALURES,
            NextPCSrc => NEXT_PC_SRC,
            NextPC    => PC_TEMP
        );

    -- 2. Contador de programa
    U_PC : entity work.PC
        port map (
            clk    => clk,
            reset  => reset,
            PC_in  => PC_TEMP,
            PC_out => PC_OUT
        );

    -- 3. Memoria de instrucciones
    U_IM : entity work.IM
        generic map (
            INIT_FILE => "instructions.txt"
        )
        port map (
            PC    => PC_OUT,
            Instr => INSTRUCTION
        );

    -- 4. Unidad de control
    U_CU : entity work.CU
        port map (
            Opcode      => INSTRUCTION(6 downto 0),
            Function3   => INSTRUCTION(14 downto 12),
            Function7   => INSTRUCTION(31 downto 25),
            ImmSrc      => IMM_SRC,
            ALUASrc     => ALUASRC,
            ALUBSrc     => ALUBSRC,
            RUWr        => RUWR,
            BrOp        => BR_OP,
            ALUOp       => ALUOP,
            DMWr        => DM_WR,
            DMCtrl      => DM_CTRL,
            RUDataWrSrc => RUDATA_WR_SRC
        );

    -- 5. Unidad de registros
    U_RU : entity work.RU
        port map (
            clk       => clk,
            reset     => reset,
            RegWrite  => RUWR,
            rs1       => INSTRUCTION(19 downto 15),
            rs2       => INSTRUCTION(24 downto 20),
            rd        => INSTRUCTION(11 downto 7),
            WriteData => RU_DATA_WR,
            ReadData1 => RU_RS1,
            ReadData2 => RU_RS2
        );

    -- 6. Unidad de inmediatos
    U_IU : entity work.IU
        port map (
            Instr  => INSTRUCTION,
            ImmSrc => IMM_SRC,
            ImmExt => IMMEXT
        );

    -- 7. Unidad aritmetico-logica
    U_ALU : entity work.ALU
        port map (
            A     => INALUA,
            B     => INALUB,
            ALUop => ALUOP,
            ALUS  => ALURES
        );

    -- 8. Unidad de saltos
    U_BU : entity work.BU
        port map (
            A         => RU_RS1,
            B         => RU_RS2,
            BrOp      => BR_OP,
            NextPCSrc => NEXT_PC_SRC
        );

    -- 9. Memoria de datos
    U_DM : entity work.DM
        port map (
            Address => ALURES,
            DataWr  => RU_RS2,
            DMWr    => DM_WR,
            DMCtrl  => DM_CTRL,
            DataRd  => DATA_RD
        );

    -- Multiplexor del operando A
    process(all)
    begin
        -- LUI: cargar inmediato superior
        if INSTRUCTION(6 downto 0) = "0110111" then
            INALUA <= (others => '0');

        elsif ALUASRC = '1' then
            INALUA <= PC_OUT;

        else
            INALUA <= RU_RS1;
        end if;
    end process;

    -- Multiplexor del operando B
    INALUB <= IMMEXT when ALUBSRC = '1'
              else RU_RS2;

    -- Multiplexor de Write-back
    process(all)
    begin
        case RUDATA_WR_SRC is

            when "00" =>
                RU_DATA_WR <= ALURES;

            when "01" =>
                RU_DATA_WR <= DATA_RD;

            when "10" =>
                RU_DATA_WR <=
                    std_logic_vector(unsigned(PC_OUT) + 4);

            when others =>
                RU_DATA_WR <= (others => '0');

        end case;
    end process;

    -- Puertos de depuracion
    dbg_pc    <= PC_OUT;
    dbg_instr <= INSTRUCTION;

end architecture Structural;
