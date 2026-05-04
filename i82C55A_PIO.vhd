-- Asynchronous Parallel I/O Chip
-- ECE 4525 Digital Design - Project 2
-- Target platform used: Nexys A7 FPGA board.

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity i82C55A_PIO is
    Port (
        D       : inout std_logic_vector(7 downto 0);
        RESET   : in    std_logic;
        CE      : in    std_logic;
        RD      : in    std_logic;
        WR      : in    std_logic;
        ACK     : in    std_logic;
        INTE    : out   std_logic;
        INTR    : out   std_logic;
        OBF     : out   std_logic;
        CR      : out   std_logic_vector(1 downto 0);
        Y1      : inout std_logic := '0';
        Y2      : inout std_logic := '0';
        P       : out   std_logic_vector(7 downto 0) := "00000000";
        A0      : in    std_logic;
        test_WR : out   std_logic;
        OE_test : out   std_logic;
        OE      : inout std_logic
    );
end i82C55A_PIO;

architecture Behavioral of i82C55A_PIO is
    signal Data_Out    : std_logic_vector(7 downto 0) := "00000000";
    signal Control_reg : std_logic_vector(1 downto 0) := "00";
    signal Status_reg  : std_logic_vector(2 downto 0) := "001";
begin

    -- Status and control register outputs
    OBF  <= Status_reg(0);
    INTE <= Status_reg(1);
    INTR <= Status_reg(2);
    CR(0) <= Control_reg(0);
    CR(1) <= Control_reg(1);

    -- Read logic
    -- OE disables the input buffer on the DIP switches during a read.
    OE <= '1' when (RD = '0') else '0';

    -- Read status register when CE is active, A0 selects status/control, RD is active,
    -- and MODE 1 is enabled.
    D(7 downto 3) <= "00000" when (CE = '0' and A0 = '1' and RD = '0' and Control_reg(0) = '1') else "ZZZZZ";
    D(2 downto 0) <= Status_reg(2 downto 0) when (CE = '0' and A0 = '1' and RD = '0' and Control_reg(0) = '1') else "ZZZ";

    -- Control register write
    -- Original report used an asynchronous WR event; final else preserves the current value.
    Control_reg <= "00" when (RESET = '1') else
                   D(1 downto 0) when (CE = '0' and A0 = '1' and WR'event and WR = '0') else
                   Control_reg;

    -- Data register write
    -- Original report writes data on a WR transition and resets the data register on RESET.
    Data_Out <= "00000000" when (RESET = '1') else
                D when (CE = '0' and A0 = '0' and WR'event and WR = '1') else
                Data_Out;

    -- Output to peripheral
    P <= "ZZZZZZZZ" when (RESET = '1') else
         Data_Out when (CE = '0') else
         "ZZZZZZZZ";

    -- Asynchronous sequential logic circuit
    Y2 <= ((WR and ACK and Y1) or
           (WR and not ACK and Y2) or
           (WR and Y1 and Y2)) and
          not CE and Control_reg(0) and not RESET;

    Y1 <= ((ACK and Y1) or
           (not WR and ACK and not Y2) or
           (not WR and Y1 and Y2)) and
          not CE and Control_reg(0) and not RESET;

    -- Status logic
    Status_reg(0) <= (not Y1 or not Y2);
    Status_reg(1) <= Control_reg(1);
    Status_reg(2) <= (not Y1 and not Y2) and Control_reg(1);

    -- Debugging LEDs
    test_WR <= WR;
    OE_test <= OE;

end Behavioral;
