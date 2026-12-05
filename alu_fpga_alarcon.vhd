-- ==================================================================
-- Archivo     : alu_fpga_alarcon.vhd
-- Proyecto    : Microcontrolador de 8 bits - Alarcon
-- Descripcion : Top-level para probar la ALU en la tarjeta DE0.
--
--   Los 8 bits de DATOS vienen del DIP switch externo (GPIO 0, J4).
--   Con los botones se guardan A, B y la operacion en registros
--   (registro con enable, Ejemplo 9.26 de LaMeres):
--     KEY0 : guarda A          <= DIP
--     KEY1 : guarda B          <= DIP
--     KEY2 : guarda ALU_Sel    <= DIP(2 downto 0)
--     SW9  : reset (abajo = borra los registros, arriba = funciona)
--
--   Salidas:
--     HEX3 HEX2 : registro A en hexadecimal
--     HEX1 HEX0 : resultado de la ALU en hexadecimal
--     LEDG3..0  : banderas N Z V C
--     LEDG9..7  : operacion guardada (ALU_Sel)
--
--   DIP con pull-up: interruptor en ON = '0' en el pin. Por eso se
--   invierte con "not": asi ON = '1' dentro del circuito.
--   Los botones KEY de la DE0 dan '0' al presionarlos; por eso
--   tambien se invierten para obtener el enable.
-- ==================================================================

library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity alu_fpga_alarcon is
  port (CLOCK_50 : in  std_logic;                       -- reloj 50 MHz
        KEY      : in  std_logic_vector(2 downto 0);    -- botones
        SW9      : in  std_logic;                       -- reset
        GPIO0_D  : in  std_logic_vector(7 downto 0);    -- DIP switch
        LEDG     : out std_logic_vector(9 downto 0);    -- LED verdes
        HEX0     : out std_logic_vector(6 downto 0);    -- resultado bajo
        HEX1     : out std_logic_vector(6 downto 0);    -- resultado alto
        HEX2     : out std_logic_vector(6 downto 0);    -- A bajo
        HEX3     : out std_logic_vector(6 downto 0);    -- A alto
        HEX0_DP  : out std_logic;
        HEX1_DP  : out std_logic;
        HEX2_DP  : out std_logic;
        HEX3_DP  : out std_logic);
end entity;

architecture alu_fpga_alarcon_arch of alu_fpga_alarcon is

  -- --------------------------------------------------------------
  -- Componentes
  -- --------------------------------------------------------------
  component alu_alarcon
    port (A       : in  std_logic_vector(7 downto 0);
          B       : in  std_logic_vector(7 downto 0);
          ALU_Sel : in  std_logic_vector(2 downto 0);
          NZVC    : out std_logic_vector(3 downto 0);
          Result  : out std_logic_vector(7 downto 0));
  end component;

  component hex_7seg_alarcon
    port (Hex_In  : in  std_logic_vector(3 downto 0);
          Hex_Out : out std_logic_vector(6 downto 0));
  end component;

  -- --------------------------------------------------------------
  -- Senales internas
  -- --------------------------------------------------------------
  signal dip       : std_logic_vector(7 downto 0);   -- DIP con ON = 1
  signal reset     : std_logic;                      -- activo en bajo
  signal EN_A      : std_logic;                      -- cargar A
  signal EN_B      : std_logic;                      -- cargar B
  signal EN_Sel    : std_logic;                      -- cargar operacion
  signal reg_A     : std_logic_vector(7 downto 0);
  signal reg_B     : std_logic_vector(7 downto 0);
  signal reg_Sel   : std_logic_vector(2 downto 0);
  signal ALU_NZVC  : std_logic_vector(3 downto 0);
  signal ALU_Res   : std_logic_vector(7 downto 0);

begin

  -- --------------------------------------------------------------
  -- Entradas
  -- --------------------------------------------------------------
  dip    <= not GPIO0_D;     -- pull-up: ON lee '0', se invierte
  reset  <= SW9;             -- SW9 abajo = '0' = reset
  EN_A   <= not KEY(0);      -- boton presionado = '0', se invierte
  EN_B   <= not KEY(1);
  EN_Sel <= not KEY(2);

  -- --------------------------------------------------------------
  -- Registros con enable (Ejemplo 9.26)
  -- --------------------------------------------------------------
  REG_A_PROC : process (CLOCK_50, reset)
  begin
    if (reset = '0') then
      reg_A <= x"00";
    elsif (CLOCK_50'event and CLOCK_50 = '1') then
      if (EN_A = '1') then
        reg_A <= dip;
      end if;
    end if;
  end process;

  REG_B_PROC : process (CLOCK_50, reset)
  begin
    if (reset = '0') then
      reg_B <= x"00";
    elsif (CLOCK_50'event and CLOCK_50 = '1') then
      if (EN_B = '1') then
        reg_B <= dip;
      end if;
    end if;
  end process;

  REG_SEL_PROC : process (CLOCK_50, reset)
  begin
    if (reset = '0') then
      reg_Sel <= "000";
    elsif (CLOCK_50'event and CLOCK_50 = '1') then
      if (EN_Sel = '1') then
        reg_Sel <= dip(2 downto 0);
      end if;
    end if;
  end process;

  -- --------------------------------------------------------------
  -- ALU
  -- --------------------------------------------------------------
  U1 : alu_alarcon
    port map (A       => reg_A,
              B       => reg_B,
              ALU_Sel => reg_Sel,
              NZVC    => ALU_NZVC,
              Result  => ALU_Res);

  -- --------------------------------------------------------------
  -- Displays: resultado en HEX1 HEX0, registro A en HEX3 HEX2
  -- --------------------------------------------------------------
  U2 : hex_7seg_alarcon
    port map (Hex_In  => ALU_Res(3 downto 0),
              Hex_Out => HEX0);

  U3 : hex_7seg_alarcon
    port map (Hex_In  => ALU_Res(7 downto 4),
              Hex_Out => HEX1);

  U4 : hex_7seg_alarcon
    port map (Hex_In  => reg_A(3 downto 0),
              Hex_Out => HEX2);

  U5 : hex_7seg_alarcon
    port map (Hex_In  => reg_A(7 downto 4),
              Hex_Out => HEX3);

  -- --------------------------------------------------------------
  -- LED: banderas y operacion
  -- --------------------------------------------------------------
  LEDG(3 downto 0) <= ALU_NZVC;     -- LEDG3 = N ... LEDG0 = C
  LEDG(6 downto 4) <= "000";        -- sin uso
  LEDG(9 downto 7) <= reg_Sel;      -- operacion guardada

  -- Puntos decimales apagados
  HEX0_DP <= '1';
  HEX1_DP <= '1';
  HEX2_DP <= '1';
  HEX3_DP <= '1';

end architecture;