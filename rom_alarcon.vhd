-- ==================================================================
-- Archivo     : rom_128x8_sync_alarcon.vhd
-- Proyecto    : Microcontrolador de 8 bits - Alarcon
--               (LaMeres, cap. 13, Ejemplo 13.9)
-- Descripcion : Memoria ROM sincrona de 128 x 8 bits.
--               Ocupa las direcciones x"00" a x"7F" y guarda el
--               programa. El dato sale en el flanco de subida.
-- ==================================================================

library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity rom_alarcon is
  port (address  : in  std_logic_vector(7 downto 0);
        clock    : in  std_logic;
        data_out : out std_logic_vector(7 downto 0));
end entity;

architecture rom_alarcon_arch of rom_alarcon is

  -- --------------------------------------------------------------
  -- Mnemonicos del set de instrucciones (Ejemplo 13.9)
  -- --------------------------------------------------------------
  -- Cargas y almacenamientos
  constant LDA_IMM : std_logic_vector(7 downto 0) := x"86";  -- A <= dato
  constant LDA_DIR : std_logic_vector(7 downto 0) := x"87";  -- A <= M[dir]
  constant LDB_IMM : std_logic_vector(7 downto 0) := x"88";  -- B <= dato
  constant LDB_DIR : std_logic_vector(7 downto 0) := x"89";  -- B <= M[dir]
  constant STA_DIR : std_logic_vector(7 downto 0) := x"96";  -- M[dir] <= A
  constant STB_DIR : std_logic_vector(7 downto 0) := x"97";  -- M[dir] <= B
  -- Datos (ALU)
  constant ADD_AB  : std_logic_vector(7 downto 0) := x"42";  -- A <= A + B
  constant SUB_AB  : std_logic_vector(7 downto 0) := x"43";  -- A <= A - B
  constant AND_AB  : std_logic_vector(7 downto 0) := x"44";  -- A <= A and B
  constant OR_AB   : std_logic_vector(7 downto 0) := x"45";  -- A <= A or B
  constant INCA    : std_logic_vector(7 downto 0) := x"46";  -- A <= A + 1
  constant INCB    : std_logic_vector(7 downto 0) := x"47";  -- B <= B + 1
  constant DECA    : std_logic_vector(7 downto 0) := x"48";  -- A <= A - 1
  constant DECB    : std_logic_vector(7 downto 0) := x"49";  -- B <= B - 1
  -- Saltos (el operando es la direccion de destino)
  constant BRA     : std_logic_vector(7 downto 0) := x"20";  -- siempre
  constant BMI     : std_logic_vector(7 downto 0) := x"21";  -- si N = 1
  constant BPL     : std_logic_vector(7 downto 0) := x"22";  -- si N = 0
  constant BEQ     : std_logic_vector(7 downto 0) := x"23";  -- si Z = 1
  constant BNE     : std_logic_vector(7 downto 0) := x"24";  -- si Z = 0
  constant BVS     : std_logic_vector(7 downto 0) := x"25";  -- si V = 1
  constant BVC     : std_logic_vector(7 downto 0) := x"26";  -- si V = 0
  constant BCS     : std_logic_vector(7 downto 0) := x"27";  -- si C = 1
  constant BCC     : std_logic_vector(7 downto 0) := x"28";  -- si C = 0

  -- --------------------------------------------------------------
  -- Arreglo de la ROM: 128 posiciones de 8 bits
  -- --------------------------------------------------------------
  type ROM_type is array (0 to 127) of std_logic_vector(7 downto 0);

  -- --------------------------------------------------------------
  -- Programa de ejemplo
  --  Dir  Contenido   Instruccion     Que hace
  --  00   86 0A       LDA_IMM x"0A"   A <= 10
  --  02   88 05       LDB_IMM x"05"   B <= 5
  --  04   42          ADD_AB          A <= A + B = 15 (x"0F")
  --  05   96 E0       STA_DIR x"E0"   port_out_00 <= A
  --  07   87 F0       LDA_DIR x"F0"   A <= port_in_00 (DIP switch)
  --  09   96 80       STA_DIR x"80"   RAM[x"80"] <= A
  --  0B   20 00       BRA     x"00"   vuelve al inicio
  -- --------------------------------------------------------------
  constant ROM : ROM_type := (0  => LDA_IMM,
                              1  => x"0A",
                              2  => LDB_IMM,
                              3  => x"05",
                              4  => ADD_AB,
                              5  => STA_DIR,
                              6  => x"E0",
                              7  => LDA_DIR,
                              8  => x"F0",
                              9  => STA_DIR,
                              10 => x"80",
                              11 => BRA,
                              12 => x"00",
                              others => x"00");

  signal EN : std_logic;

begin

  -- La ROM solo responde a las direcciones 0 a 127
  enable : process (address)
  begin
    if ((to_integer(unsigned(address)) >= 0) and
        (to_integer(unsigned(address)) <= 127)) then
      EN <= '1';
    else
      EN <= '0';
    end if;
  end process;

  -- Lectura sincrona: el dato sale en el flanco de subida
  memory : process (clock)
  begin
    if (clock'event and clock = '1') then
      if (EN = '1') then
        data_out <= ROM(to_integer(unsigned(address)));
      end if;
    end if;
  end process;

end architecture;