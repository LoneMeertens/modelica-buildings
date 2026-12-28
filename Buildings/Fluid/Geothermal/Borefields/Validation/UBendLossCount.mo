within Buildings.Fluid.Geothermal.Borefields.Validation;
model UBendLossCount
  "The U-bend loss is counted once per borehole, not once per segment"
  extends Modelica.Icons.Example;

  package Medium = Buildings.Media.Antifreeze.PropyleneGlycolWater(
      property_T=293.15, X_a=0.25) "Circulating fluid";

  parameter Modelica.Units.SI.MassFlowRate mBor_flow_nominal = 0.3
    "Mass flow rate through one borehole";
  parameter Real kUBend(unit="1", min=0) = 2 "Minor loss coefficient of the U-bend";

  parameter Buildings.Fluid.Geothermal.Borefields.Data.Borefield.Template borFieDat(
    filDat=Buildings.Fluid.Geothermal.Borefields.Validation.BaseClasses.ConstantHeatInjection_100Boreholes_Filling(),
    conDat=Buildings.Fluid.Geothermal.Borefields.Validation.BaseClasses.ConstantHeatInjection_100Boreholes_Configuration(
      mBor_flow_nominal=mBor_flow_nominal),
    soiDat=Buildings.Fluid.Geothermal.Borefields.Validation.BaseClasses.ConstantHeatInjection_100Boreholes_Soil())
    "Borefield data";

  // The same borefield at two discretisations. The U-bend is one physical fitting at the
  // bottom of the borehole, so the pressure drop must not depend on how many segments the
  // borehole is divided into. Before the fix the loss was applied in every segment and
  // dp scaled with nSeg: a total minor-loss coefficient of 2*nSeg instead of kUBend.
  Buildings.Fluid.Geothermal.Borefields.OneUTube borHol2(
    redeclare package Medium = Medium,
    borFieDat=borFieDat,
    nSeg=2,
    kUBend=kUBend,
    computePressureDrop=true,
    fidelity=Buildings.Fluid.Types.FidelityLevel.ReferenceTemperature,
    T_ref=293.15,
    tLoaAgg=300,
    TExt0_start=293.15,
    TFlu_start=fill(293.15, 2),
    dT_dz=0,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial)
    "Borefield resolved with two segments per borehole"
    annotation (Placement(transformation(extent={{-10,30},{10,50}})));

  Buildings.Fluid.Geothermal.Borefields.OneUTube borHol10(
    redeclare package Medium = Medium,
    borFieDat=borFieDat,
    nSeg=10,
    kUBend=kUBend,
    computePressureDrop=true,
    fidelity=Buildings.Fluid.Types.FidelityLevel.ReferenceTemperature,
    T_ref=293.15,
    tLoaAgg=300,
    TExt0_start=293.15,
    TFlu_start=fill(293.15, 10),
    dT_dz=0,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial)
    "The same borefield resolved with ten segments per borehole"
    annotation (Placement(transformation(extent={{-10,-50},{10,-30}})));

  Buildings.Fluid.Sources.MassFlowSource_T sou2(
    redeclare package Medium = Medium,
    m_flow=mBor_flow_nominal*borFieDat.conDat.nBor,
    T=293.15,
    nPorts=1) "Imposed flow, so that both cases see the same velocity"
    annotation (Placement(transformation(extent={{-60,30},{-40,50}})));
  Buildings.Fluid.Sources.MassFlowSource_T sou10(
    redeclare package Medium = Medium,
    m_flow=mBor_flow_nominal*borFieDat.conDat.nBor,
    T=293.15,
    nPorts=1) "Imposed flow, so that both cases see the same velocity"
    annotation (Placement(transformation(extent={{-60,-50},{-40,-30}})));
  Buildings.Fluid.Sources.Boundary_pT sin2(
    redeclare package Medium = Medium, nPorts=1, p=100000, T=293.15)
    "Pressure reference" annotation (Placement(transformation(extent={{60,30},{40,50}})));
  Buildings.Fluid.Sources.Boundary_pT sin10(
    redeclare package Medium = Medium, nPorts=1, p=100000, T=293.15)
    "Pressure reference" annotation (Placement(transformation(extent={{60,-50},{40,-30}})));

  Modelica.Units.SI.PressureDifference dp2 = abs(borHol2.dp)
    "Borehole pressure drop with two segments";
  Modelica.Units.SI.PressureDifference dp10 = abs(borHol10.dp)
    "Borehole pressure drop with ten segments";

equation
  connect(sou2.ports[1], borHol2.port_a);
  connect(borHol2.port_b, sin2.ports[1]);
  connect(sou10.ports[1], borHol10.port_a);
  connect(borHol10.port_b, sin10.ports[1]);

  assert(abs(dp2 - dp10) < 1.0,
    "The borehole pressure drop depends on the number of segments: "
    + String(dp2) + " Pa with two segments against " + String(dp10)
    + " Pa with ten. The U-bend loss is being applied more than once.",
    AssertionLevel.error);

  annotation (
    experiment(Tolerance=1e-6, StopTime=3600),
    __Dymola_Commands(file=
      "modelica://Buildings/Resources/Scripts/Dymola/Fluid/Geothermal/Borefields/Validation/UBendLossCount.mos"
      "Simulate and Plot"),
    Documentation(info="<html>
<p>
The U-bend at the bottom of a borehole is one fitting. Its minor loss must therefore be
charged once per borehole, independently of the number of segments the borehole is divided
into. This validation model runs the same borefield at two discretisations, two segments and
ten, with an imposed flow rate so that both see the same velocity, and asserts that the
pressure drop is the same.
</p>
<p>
Before the fix of December 2026 the coefficient was passed to every segment, and
<a href=\"modelica://Buildings.Fluid.Geothermal.Borefields.BaseClasses.Boreholes.BaseClasses.InternalHEXOneUTube\">
InternalHEXOneUTube</a> applied half of it in each of the two pipes, so the borehole charged
a total of <i>nSeg</i>&nbsp;&middot;&nbsp;<code>kUBend</code>. With ten segments and the
default <code>kUBend</code> of 2 that is a total coefficient of 20 instead of 2, worth about
770 Pa, or 5 % of the borehole pressure drop, in the 100-borehole example.
</p>
</html>", revisions="<html>
<ul>
<li>
December 28, 2026, by Lone Meertens:<br/>
First implementation.
</li>
</ul>
</html>"));
end UBendLossCount;
