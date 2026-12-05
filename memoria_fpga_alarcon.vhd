-- ==================================================================
-- Archivo     : memory_fpga_alarcon.vhd
-- Proyecto    : Microcontrolador de 8 bits - Alarcon
-- Descripcion : Top-level para probar la memoria en la tarjeta DE0.
--
--   Los 8 bits del DIP switch externo (GPIO 0, J4) sirven para:
--     - la direccion, que se guarda en un registro con KEY1
--     - el dato a escribir, que se escribe con KEY2
--     - el puerto de entrada port_in_00 (direccion x"F0")
--
--   Botones:
--     KEY0 : reset (pone en x"00" la direccion y los puertos de salida)
--     KEY1 : guardar direccion   (direccion <= DIP)
--     KEY2 : escribir            (M[direccion] <= DIP)
--
--   Salidas:
--     HEX3 HEX2 : direccion guardada en hexadecimal
--     HEX1 HEX0 : dato leido en esa direccion en hexadecimal
--     LEDG7..0  : port_out_00 (lo que se escribe en x"E0")
--     LEDG8     : encendido mientras se presiona KEY1
--     LEDG9     : encendido mientras se presiona KEY2
--
--   Los puertos que no se usan: entradas en x"00", salidas en open.
-- ==================================================================

library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity memoria_fpga_alarcon is
  port (CLOCK_50 : in  std_logic;                       -- reloj 50 MHz
        KEY      : in  std_logic_vector(2 downto 0);    -- botones
        GPIO0_D  : in  std_logic_vector(7 downto 0);    -- DIP switch
        LEDG     : out std_logic_vector(9 downto 0);    -- LED verdes
        HEX0     : out std_logic_vector(6 downto 0);    -- dato bajo
        HEX1     : out std_logic_vector(6 downto 0);    -- dato alto
        HEX2     : out std_logic_vector(6 downto 0);    -- direccion baja
        HEX3     : out std_logic_vector(6 downto 0);    -- direccion alta
        HEX0_DP  : out std_logic;
        HEX1_DP  : out std_logic;
        HEX2_DP  : out std_logic;
        HEX3_DP  : out std_logic);
end entity;

architecture memoria_fpga_alarcon_arch of memoria_fpga_alarcon is

  -- --------------------------------------------------------------
  -- Componentes
  -- --------------------------------------------------------------
  component memoria_alarcon
    port (address     : in  std_logic_vector(7 downto 0);
          data_in     : in  std_logic_vector(7 downto 0);
          write       : in  std_logic;
          port_in_00  : in  std_logic_vector(7 downto 0);
          port_in_01  : in  std_logic_vector(7 downto 0);
          port_in_02  : in  std_logic_vector(7 downto 0);
          port_in_03  : in  std_logic_vector(7 downto 0);
          port_in_04  : in  std_logic_vector(7 downto 0);
          port_in_05  : in  std_logic_vector(7 downto 0);
          port_in_06  : in  std_logic_vector(7 downto 0);
          port_in_07  : in  std_logic_vector(7 downto 0);
          port_in_08  : in  std_logic_vector(7 downto 0);
          port_in_09  : in  std_logic_vector(7 downto 0);
          port_in_10  : in  std_logic_vector(7 downto 0);
          port_in_11  : in  std_logic_vector(7 downto 0);
          port_in_12  : in  std_logic_vector(7 downto 0);
          port_in_13  : in  std_logic_vector(7 downto 0);
          port_in_14  : in  std_logic_vector(7 downto 0);
          port_in_15  : in  std_logic_vector(7 downto 0);
          clock       : in  std_logic;
          reset       : in  std_logic;
          data_out    : out std_logic_vector(7 downto 0);
          port_out_00 : out std_logic_vector(7 downto 0);
          port_out_01 : out std_logic_vector(7 downto 0);
          port_out_02 : out std_logic_vector(7 downto 0);
          port_out_03 : out std_logic_vector(7 downto 0);
          port_out_04 : out std_logic_vector(7 downto 0);
          port_out_05 : out std_logic_vector(7 downto 0);
          port_out_06 : out std_logic_vector(7 downto 0);
          port_out_07 : out std_logic_vector(7 downto 0);
          port_out_08 : out std_logic_vector(7 downto 0);
          port_out_09 : out std_logic_vector(7 downto 0);
          port_out_10 : out std_logic_vector(7 downto 0);
          port_out_11 : out std_logic_vector(7 downto 0);
          port_out_12 : out std_logic_vector(7 downto 0);
          port_out_13 : out std_logic_vector(7 downto 0);
          port_out_14 : out std_logic_vector(7 downto 0);
          port_out_15 : out std_logic_vector(7 downto 0));
  end component;

  component hex_7seg_alarcon
    port (Hex_In  : in  std_logic_vector(3 downto 0);
          Hex_Out : out std_logic_vector(6 downto 0));
  end component;

  -- --------------------------------------------------------------
  -- Senales internas
  -- --------------------------------------------------------------
  signal dip        : std_logic_vector(7 downto 0);   -- DIP con ON = 1
  signal reset      : std_logic;                      -- activo en bajo
  signal EN_addr    : std_logic;                      -- guardar direccion
  signal write_int  : std_logic;                      -- escribir
  signal reg_addr   : std_logic_vector(7 downto 0);   -- direccion guardada
  signal mem_data   : std_logic_vector(7 downto 0);   -- dato leido
  signal port_out_0 : std_logic_vector(7 downto 0);   -- puerto de salida 00

begin

  -- --------------------------------------------------------------
  -- Entradas
  -- --------------------------------------------------------------
  dip       <= not GPIO0_D;    -- pull-up: ON lee '0', se invierte
  reset     <= KEY(0);         -- KEY0 presionado = '0' = reset
  EN_addr   <= not KEY(1);     -- KEY1 presionado: guardar direccion
  write_int <= not KEY(2);     -- KEY2 presionado: escribir

  -- --------------------------------------------------------------
  -- Registro de direccion con enable (Ejemplo 9.26)
  -- --------------------------------------------------------------
  REG_ADDR_PROC : process (CLOCK_50, reset)
  begin
    if (reset = '0') then
      reg_addr <= x"00";
    elsif (CLOCK_50'event and CLOCK_50 = '1') then
      if (EN_addr = '1') then
        reg_addr <= dip;
      end if;
    end if;
  end process;

  -- --------------------------------------------------------------
  -- Sistema de memoria
  -- --------------------------------------------------------------
  U1 : memoria_alarcon
    port map (address     => reg_addr,
              data_in     => dip,
              write       => write_int,
              port_in_00  => dip,
              port_in_01  => x"00",
              port_in_02  => x"00",
              port_in_03  => x"00",
              port_in_04  => x"00",
              port_in_05  => x"00",
              port_in_06  => x"00",
              port_in_07  => x"00",
              port_in_08  => x"00",
              port_in_09  => x"00",
              port_in_10  => x"00",
              port_in_11  => x"00",
              port_in_12  => x"00",
              port_in_13  => x"00",
              port_in_14  => x"00",
              port_in_15  => x"00",
              clock       => CLOCK_50,
              reset       => reset,
              data_out    => mem_data,
              port_out_00 => port_out_0,
              port_out_01 => open,
              port_out_02 => open,
              port_out_03 => open,
              port_out_04 => open,
              port_out_05 => open,
              port_out_06 => open,
              port_out_07 => open,
              port_out_08 => open,
              port_out_09 => open,
              port_out_10 => open,
              port_out_11 => open,
              port_out_12 => open,
              port_out_13 => open,
              port_out_14 => open,
              port_out_15 => open);

  -- --------------------------------------------------------------
  -- Displays: dato en HEX1 HEX0, direccion en HEX3 HEX2
  -- --------------------------------------------------------------
  U2 : hex_7seg_alarcon
    port map (Hex_In  => mem_data(3 downto 0),
              Hex_Out => HEX0);

  U3 : hex_7seg_alarcon
    port map (Hex_In  => mem_data(7 downto 4),
              Hex_Out => HEX1);

  U4 : hex_7seg_alarcon
    port map (Hex_In  => reg_addr(3 downto 0),
              Hex_Out => HEX2);

  U5 : hex_7seg_alarcon
    port map (Hex_In  => reg_addr(7 downto 4),
              Hex_Out => HEX3);

  -- --------------------------------------------------------------
  -- LED
  -- --------------------------------------------------------------
  LEDG(7 downto 0) <= port_out_0;   -- puerto de salida 00 (x"E0")
  LEDG(8)          <= EN_addr;      -- guardando direccion
  LEDG(9)          <= write_int;    -- escribiendo

  -- Puntos decimales apagados
  HEX0_DP <= '1';
  HEX1_DP <= '1';
  HEX2_DP <= '1';
  HEX3_DP <= '1';

end architecture;