within Buildings.Fluid;
package Types "Package with type definitions"
  extends Modelica.Icons.TypesPackage;

  type EfficiencyCurves = enumeration(
      Constant "constant",
      Polynomial "Polynomial",
      QuadraticLinear "quadratic in x1, linear in x2")
    "Enumeration to define the efficiency curves";
  type CvTypes = enumeration(
      OpPoint "flow coefficient defined by m_flow_nominal/sqrt(dp_nominal)",
      Kv "Kv (metric) flow coefficient",
      Cv "Cv (US) flow coefficient",
      Av "Av (metric) flow coefficient")
    "Enumeration to define the choice of valve flow coefficient" annotation (
      Documentation(info="<html>

<p>
Enumeration to define the choice of valve flow coefficient
(to be selected via choices menu):
</p>

<table summary=\"summary\"  border=\"1\">
<tr><th>Enumeration</th>
    <th>Description</th></tr>

<tr><td>OpPoint</td>
    <td>flow coefficient defined by ratio m_flow_nominal/sqrt(dp_nominal)</td></tr>

<tr><td>Kv</td>
    <td>Kv (metric) flow coefficient</td></tr>

<tr><td>Cv</td>
    <td>Cv (US) flow coefficient</td></tr>

<tr><td>Av</td>
    <td>Av (metric) flow coefficient</td></tr>

</table>

<p>
The details of the coefficients are explained in the
<a href=\"modelica://Modelica.Fluid.UsersGuide.ComponentDefinition.ValveCharacteristics\">
Users Guide</a>.
</p>

</html>"));
  type FluidProperties = enumeration(
      Constant
        "Use user-specified constant density and dynamic viscosity",
      DefaultTemperature
        "Evaluate density and dynamic viscosity at a fixed reference temperature",
      ActualTemperature
        "Evaluate density and dynamic viscosity from the current fluid temperature")
    "Enumeration to configure fluid-property evaluation"
  annotation (Documentation(info="<html>
<p>
Enumeration to configure how fluid properties are evaluated in pressure drop
calculations.
</p>
<p>
The enumeration is used by models that can compute pressure drop from fluid
density and dynamic viscosity, and that provide different options for evaluating
these properties.
</p>
<h4>Options</h4>
<ul>
<li>
<code>Constant</code>: The model uses user-specified constant values for density
and dynamic viscosity.
</li>
<li>
<code>DefaultTemperature</code>: The model evaluates density and dynamic
viscosity at a fixed reference temperature. The resulting values remain fixed
during the simulation.
</li>
<li>
<code>ActualTemperature</code>: The model evaluates density and dynamic
viscosity from the current fluid temperature during the simulation.
</li>
</ul>
<p>
Using <code>ActualTemperature</code> can increase the computational cost because
the fluid properties are evaluated during the simulation. For large flow
networks, <code>Constant</code> or <code>DefaultTemperature</code> can be more
efficient.
</p>
</html>", revisions="<html>
<ul>
<li>
August 7, 2026, by Lone Meertens:<br/>
First implementation for configuring fluid-property evaluation in pressure drop
calculations.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4687\">Buildings, #4687</a>.
</li>
</ul>
</html>"));

  type FidelityLevel = enumeration(
      Nominal
        "Nominal pressure drop scaled from one design point; properties from the medium",
      ReferenceTemperature
        "Darcy-Weisbach pressure drop; properties at a fixed reference temperature",
      PerComponent
        "Darcy-Weisbach pressure drop; properties from the component's own fluid state",
      PerElement
        "Darcy-Weisbach pressure drop; properties from each discretisation element's state")
    "Enumeration to select the modelling fidelity of pressure drop and fluid properties"
    annotation (Documentation(info="<html>
<p>
Enumeration that selects, with a single parameter, how a component evaluates its
pressure drop and the fluid properties that enter the pressure drop and the convective
resistance. It replaces the combination of
<a href=\"modelica://Buildings.Fluid.Types.FluidProperties\">FluidProperties</a>,
<a href=\"modelica://Buildings.Fluid.Types.PropertyResolution\">PropertyResolution</a>
and the two boolean switches <code>use_TDepRConv</code> and
<code>use_detailedPressureDrop</code>, of which only four combinations are meaningful.
</p>
<p>
The levels are defined on the model rather than on any particular component, so they
apply to pipes and to borefields alike:
</p>
<table summary=\"fidelity levels\" border=\"1\">
<tr><th>Level</th><th>Pressure drop</th><th>Properties</th><th>Evaluated</th></tr>
<tr><td>Nominal</td><td>nominal, proportional to the square of the mass flow rate</td>
    <td>constants of the medium</td><td>once, at translation</td></tr>
<tr><td>ReferenceTemperature</td><td>Darcy-Weisbach</td>
    <td>at a fixed reference temperature</td><td>once, at translation</td></tr>
<tr><td>PerComponent</td><td>Darcy-Weisbach</td>
    <td>at the component's own fluid state</td><td>every step, once per component</td></tr>
<tr><td>PerElement</td><td>Darcy-Weisbach</td>
    <td>at each discretisation element's fluid state</td><td>every step, once per element</td></tr>
</table>
<p>
Which levels a component can reach depends on how finely it is discretised. A single
<a href=\"modelica://Buildings.Fluid.FixedResistances.PlugFlowPipe\">PlugFlowPipe</a>
has one fluid state, so <code>PerElement</code> coincides with <code>PerComponent</code>
for it; a discretised pipe or a borehole with several segments distinguishes them.
</p>
</html>"));

  type PropertyResolution = enumeration(
      PerSegment
        "Evaluate fluid properties from each segment's own fluid state",
      PerLeg
        "Evaluate fluid properties once per U-tube leg, from the leg-average state")
    "Enumeration to configure the spatial resolution of fluid-property evaluation"
    annotation (Documentation(info="<html>
<p>
Enumeration to configure the spatial resolution at which temperature-dependent fluid
properties are evaluated inside a borehole. It is orthogonal to
<a href=\"modelica://Buildings.Fluid.Types.FluidProperties\">FluidProperties</a>, which
selects the temperature at which they are evaluated.
</p>
<table summary=\"resolutions\" border=\"1\">
<tr><th>Enumeration</th><th>Description</th></tr>
<tr><td>PerSegment</td><td>Each discretisation segment evaluates its own properties.</td></tr>
<tr><td>PerLeg</td><td>One evaluation per U-tube leg, from the leg-average fluid state,
shared by every segment of that leg.</td></tr>
</table>
</html>"));
  type HeatExchangerConfiguration = enumeration(
      ParallelFlow "Parallel flow",
      CounterFlow "Counter flow",
      CrossFlowUnmixed "Cross flow, both streams unmixed",
      CrossFlowStream1MixedStream2Unmixed
        "Cross flow, stream 1 mixed, stream 2 unmixed",
      CrossFlowStream1UnmixedStream2Mixed
        "Cross flow, stream 1 unmixed, stream 2 mixed",
      ConstantTemperaturePhaseChange "Constant temperature phase change in one stream")
    "Enumeration for heat exchanger construction"
  annotation(Documentation(info="<html>
<p>
 Enumeration that defines the heat exchanger construction.
</p>
<p>
The following heat exchanger configurations are available in this enumeration:
</p>
<table summary=\"summary\" border=\"1\">
<tr><th>Enumeration</th><th>Description</th></tr>
<tr><td>ParallelFlow</td><td>Parallel flow</td></tr>
<tr><td>CounterFlow</td><td>Counter flow</td></tr>
<tr><td>CrossFlowUnmixed</td><td>Cross flow, both streams unmixed</td></tr>
<tr><td>CrossFlowStream1MixedStream2Unmixed</td><td>Cross flow, stream 1 mixed, stream 2 unmixed</td></tr>
<tr><td>CrossFlowStream1UnmixedStream2Mixed</td><td>Cross flow, stream 1 unmixed, stream 2 mixed</td></tr>
<tr><td>ConstantTemperaturePhaseChange</td><td>Constant temperature phase change in one stream</td></tr>
</table>
<p>
Note that for a given heat exchanger, the
 <code>HeatExchangerConfiguration</code> is fixed. However, if the capacity
 flow rates change, then the
 <a href=\"modelica://Buildings.Fluid.Types.HeatExchangerFlowRegime\">
 Buildings.Fluid.Types.HeatExchangerFlowRegime</a> may change. For example,
 a counter flow heat exchanger has <code>HeatExchangerConfiguration=CounterFlow</code>,
 but the <a href=\"modelica://Buildings.Fluid.Types.HeatExchangerFlowRegime\">
 Buildings.Fluid.Types.HeatExchangerFlowRegime</a> can change to parallel flow if one of the two capacity flow rates reverts
 its direction.
 </p>
</html>", revisions=
          "<html>
<ul>
<li>
March 27, 2017, by Michael Wetter:<br/>
Added <code>ConstantTemperaturePhaseChange</code>.<br/>
This is for
<a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/694\">
Buildings #694</a>.
</li>
<li>
February 18, 2009, by Michael Wetter:<br/>
First implementation.
</li>
</ul>
</html>"));

  type HeatExchangerFlowRegime = enumeration(
      ParallelFlow "Parallel flow",
      CounterFlow "Counter flow",
      CrossFlowUnmixed "Cross flow, both streams unmixed",
      CrossFlowCMinMixedCMaxUnmixed "Cross flow, CMin mixed,   CMax unmixed",
      CrossFlowCMinUnmixedCMaxMixed "Cross flow, CMin unmixed, CMax mixed",
      ConstantTemperaturePhaseChange "Constant temperature phase change in one stream")
    "Enumeration for heat exchanger flow configuration"
  annotation(Documentation(info="<html>
<p>
 Enumeration to define the heat exchanger flow regime.
</p>
<p>
This enumeration defines for the current capacity flow rate the kind of
heat transfer relation that will be used to compute the relation between
effectiveness and Number of Transfer Units.
</p>
<p>
The following heat exchanger flow regimes are available in this enumeration:
</p>
<table summary=\"summary\" border=\"1\">
<tr><th>Enumeration</th><th>Description</th></tr>
<tr><td>ParallelFlow</td><td>Parallel flow</td></tr>
<tr><td>CounterFlow</td><td>Counter flow</td></tr>
<tr><td>CrossFlowUnmixed</td><td>Cross flow, both streams unmixed</td></tr>
<tr><td>CrossFlowCMinMixedCMaxUnmixed</td><td>Cross flow, CMin mixed,   CMax unmixed</td></tr>
<tr><td>CrossFlowCMinUnmixedCMaxMixed</td><td>Cross flow, CMin unmixed, CMax mixed</td></tr>
<tr><td>ConstantTemperaturePhaseChange</td><td>Constant temperature phase change in one stream</td></tr>
</table>
</html>", revisions="<html>
<ul>
<li>
March 27, 2017, by Michael Wetter:<br/>
Added <code>ConstantTemperaturePhaseChange</code>.<br/>
This is for
<a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/694\">
Buildings #694</a>.
</li>
<li>
February 18, 2009, by Michael Wetter:<br/>
First implementation.
</li>
</ul>
</html>"));
  type InputType = enumeration(
      Constant "Use parameter to set stage",
      Stages "Use integer input to select stage",
      Continuous "Use continuous, real input") "Input options for movers"
    annotation (Documentation(info="<html>
<p>
This type allows defining which type of input should be used for movers.
This can either be
</p>
<ol>
<li>
a constant set point declared by a parameter,
</li>
<li>
a series of possible set points that can be switched using an integer input, or
</li>
<li>
a continuously variable set point.
</li>
</ol>
</html>", revisions="<html>
<ul>
<li>
April 2, 2015, by Filip Jorissen:<br/>
First implementation.
</li>
</ul>
</html>"));

 annotation (preferredView="info", Documentation(info="<html>
<p>
This package contains type definitions.
</p>
</html>"));
end Types;
