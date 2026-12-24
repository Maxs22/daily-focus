import 'package:flutter/material.dart';

/// Joints of a pose in a unit square (0..1), side view facing right unless
/// noted. Order: head, neck, hip, elbow/hand near, elbow/hand far,
/// knee/foot near, knee/foot far. "Far" limbs are drawn darker, behind.
const int poseJointCount = 11;

typedef _P = List<Offset>;

_P _pose(
  Offset head,
  Offset neck,
  Offset hip,
  Offset elbowN,
  Offset handN,
  Offset elbowF,
  Offset handF,
  Offset kneeN,
  Offset footN,
  Offset kneeF,
  Offset footF,
) =>
    [head, neck, hip, elbowN, handN, elbowF, handF, kneeN, footN, kneeF, footF];

const _o = Offset.new;

// --- Standing family -------------------------------------------------------
final _standSide = _pose(_o(.50, .11), _o(.50, .23), _o(.50, .52),
    _o(.52, .37), _o(.53, .51), _o(.48, .37), _o(.47, .51),
    _o(.51, .73), _o(.52, .95), _o(.49, .73), _o(.47, .95));
final _squatSide = _pose(_o(.57, .31), _o(.50, .40), _o(.36, .65),
    _o(.65, .42), _o(.80, .41), _o(.63, .44), _o(.78, .44),
    _o(.57, .69), _o(.52, .95), _o(.55, .71), _o(.47, .95));
final _jumpArmsUp = _pose(_o(.50, .12), _o(.50, .24), _o(.50, .53),
    _o(.54, .13), _o(.57, .02), _o(.46, .13), _o(.43, .02),
    _o(.52, .72), _o(.53, .90), _o(.48, .72), _o(.46, .90));
final _squatArmsBack = _pose(_o(.57, .31), _o(.50, .40), _o(.36, .65),
    _o(.42, .52), _o(.32, .58), _o(.40, .53), _o(.30, .60),
    _o(.57, .69), _o(.52, .95), _o(.55, .71), _o(.47, .95));
final _wallSitA = _pose(_o(.30, .25), _o(.30, .36), _o(.30, .66),
    _o(.36, .50), _o(.46, .62), _o(.33, .51), _o(.43, .63),
    _o(.53, .66), _o(.53, .95), _o(.51, .67), _o(.50, .95));
final _wallSitB = _pose(_o(.30, .26), _o(.30, .37), _o(.30, .66),
    _o(.36, .51), _o(.47, .63), _o(.33, .52), _o(.44, .64),
    _o(.53, .66), _o(.53, .95), _o(.51, .67), _o(.50, .95));

// Front view (near = viewer's left side of the body).
final _frontStand = _pose(_o(.50, .11), _o(.50, .23), _o(.50, .52),
    _o(.42, .36), _o(.39, .50), _o(.58, .36), _o(.61, .50),
    _o(.46, .73), _o(.45, .95), _o(.54, .73), _o(.55, .95));
final _frontStar = _pose(_o(.50, .11), _o(.50, .23), _o(.50, .52),
    _o(.38, .13), _o(.30, .03), _o(.62, .13), _o(.70, .03),
    _o(.39, .73), _o(.30, .94), _o(.61, .73), _o(.70, .94));
final _skaterA = _pose(_o(.62, .21), _o(.60, .32), _o(.56, .58),
    _o(.48, .42), _o(.38, .50), _o(.68, .40), _o(.74, .30),
    _o(.62, .76), _o(.64, .95), _o(.46, .76), _o(.36, .88));
final _skaterB = _pose(_o(.38, .21), _o(.40, .32), _o(.44, .58),
    _o(.52, .42), _o(.62, .50), _o(.32, .40), _o(.26, .30),
    _o(.38, .76), _o(.36, .95), _o(.54, .76), _o(.64, .88));

// Running in place.
final _runA = _pose(_o(.50, .11), _o(.50, .23), _o(.50, .52),
    _o(.44, .36), _o(.40, .26), _o(.58, .37), _o(.62, .48),
    _o(.51, .73), _o(.52, .95), _o(.64, .54), _o(.61, .75));
final _runB = _pose(_o(.50, .11), _o(.50, .23), _o(.50, .52),
    _o(.58, .37), _o(.64, .28), _o(.44, .37), _o(.40, .48),
    _o(.65, .53), _o(.62, .74), _o(.49, .73), _o(.48, .95));

// Lunge.
final _lungeDown = _pose(_o(.48, .25), _o(.48, .36), _o(.48, .66),
    _o(.51, .51), _o(.52, .64), _o(.46, .51), _o(.45, .64),
    _o(.68, .68), _o(.68, .95), _o(.39, .86), _o(.20, .93));

// --- Floor family (head to the right) ---------------------------------------
final _plankHigh = _pose(_o(.84, .49), _o(.76, .54), _o(.46, .60),
    _o(.76, .72), _o(.76, .90), _o(.74, .72), _o(.73, .90),
    _o(.28, .74), _o(.10, .88), _o(.29, .73), _o(.12, .88));
final _pushupLow = _pose(_o(.86, .69), _o(.77, .73), _o(.46, .76),
    _o(.66, .80), _o(.76, .90), _o(.64, .81), _o(.73, .90),
    _o(.28, .82), _o(.10, .90), _o(.29, .82), _o(.12, .90));
final _forearmPlankA = _pose(_o(.85, .66), _o(.76, .70), _o(.46, .72),
    _o(.76, .90), _o(.90, .90), _o(.74, .90), _o(.88, .90),
    _o(.28, .81), _o(.10, .90), _o(.29, .81), _o(.12, .90));
final _forearmPlankB = _pose(_o(.85, .65), _o(.76, .70), _o(.46, .70),
    _o(.76, .90), _o(.90, .90), _o(.74, .90), _o(.88, .90),
    _o(.28, .80), _o(.10, .90), _o(.29, .80), _o(.12, .90));
final _climberKnee = _pose(_o(.84, .49), _o(.76, .54), _o(.46, .60),
    _o(.76, .72), _o(.76, .90), _o(.74, .72), _o(.73, .90),
    _o(.62, .72), _o(.50, .84), _o(.29, .73), _o(.12, .88));
final _sidePlankA = _pose(_o(.80, .56), _o(.74, .66), _o(.44, .76),
    _o(.66, .70), _o(.52, .72), _o(.76, .90), _o(.88, .90),
    _o(.28, .84), _o(.12, .90), _o(.29, .85), _o(.13, .91));
final _sidePlankB = _pose(_o(.80, .54), _o(.74, .65), _o(.44, .71),
    _o(.74, .50), _o(.74, .36), _o(.76, .90), _o(.88, .90),
    _o(.28, .82), _o(.12, .90), _o(.29, .83), _o(.13, .91));
final _supermanDown = _pose(_o(.82, .83), _o(.74, .87), _o(.46, .89),
    _o(.88, .88), _o(.97, .88), _o(.86, .89), _o(.95, .89),
    _o(.28, .90), _o(.10, .91), _o(.29, .90), _o(.12, .91));
final _supermanUp = _pose(_o(.82, .74), _o(.74, .80), _o(.46, .88),
    _o(.87, .74), _o(.97, .67), _o(.85, .75), _o(.95, .69),
    _o(.28, .86), _o(.10, .78), _o(.29, .86), _o(.12, .79));
// Dips: hands on a bench behind, facing right.
final _dipUp = _pose(_o(.39, .25), _o(.36, .36), _o(.40, .63),
    _o(.33, .49), _o(.30, .62), _o(.31, .50), _o(.28, .62),
    _o(.62, .64), _o(.66, .92), _o(.60, .65), _o(.63, .92));
final _dipDown = _pose(_o(.41, .37), _o(.38, .48), _o(.42, .77),
    _o(.25, .49), _o(.30, .62), _o(.23, .50), _o(.28, .62),
    _o(.62, .70), _o(.66, .92), _o(.60, .71), _o(.63, .92));

final _shoulderTap = _pose(_o(.84, .49), _o(.76, .54), _o(.46, .60),
    _o(.88, .68), _o(.79, .57), _o(.74, .72), _o(.73, .90),
    _o(.28, .74), _o(.10, .88), _o(.29, .73), _o(.12, .88));
// Reverse tabletop, belly up: hands behind on the left, feet on the right.
final _crabA = _pose(_o(.24, .53), _o(.29, .62), _o(.56, .63),
    _o(.26, .76), _o(.24, .90), _o(.29, .76), _o(.28, .90),
    _o(.74, .59), _o(.78, .90), _o(.72, .60), _o(.74, .90));
final _crabB = _pose(_o(.28, .52), _o(.33, .61), _o(.60, .62),
    _o(.36, .74), _o(.38, .86), _o(.32, .76), _o(.30, .90),
    _o(.76, .59), _o(.80, .90), _o(.80, .62), _o(.88, .86));

// Battle ropes: athletic half squat, arms alternating up and down.
final _ropesA = _pose(_o(.50, .22), _o(.47, .33), _o(.36, .60),
    _o(.58, .34), _o(.70, .28), _o(.56, .46), _o(.68, .54),
    _o(.52, .72), _o(.50, .95), _o(.47, .74), _o(.40, .95));
final _ropesB = _pose(_o(.50, .23), _o(.47, .34), _o(.36, .61),
    _o(.57, .46), _o(.69, .54), _o(.58, .35), _o(.70, .29),
    _o(.52, .73), _o(.50, .95), _o(.47, .75), _o(.40, .95));
// Step jumps: crouch in front of the step, then land on top of it.
final _stepCrouch = _pose(_o(.40, .33), _o(.34, .42), _o(.20, .66),
    _o(.26, .52), _o(.16, .58), _o(.24, .53), _o(.14, .60),
    _o(.40, .70), _o(.36, .95), _o(.38, .72), _o(.31, .95));
final _stepLand = _pose(_o(.76, .21), _o(.71, .31), _o(.62, .56),
    _o(.82, .35), _o(.94, .33), _o(.80, .37), _o(.92, .36),
    _o(.80, .59), _o(.76, .78), _o(.78, .61), _o(.71, .78));

// Lying on the back, head to the left.
final _bridgeDown = _pose(_o(.12, .84), _o(.22, .87), _o(.52, .88),
    _o(.34, .92), _o(.46, .93), _o(.33, .92), _o(.45, .93),
    _o(.67, .70), _o(.77, .93), _o(.65, .71), _o(.74, .93));
final _bridgeUp = _pose(_o(.12, .84), _o(.22, .87), _o(.50, .67),
    _o(.34, .92), _o(.46, .93), _o(.33, .92), _o(.45, .93),
    _o(.69, .64), _o(.77, .93), _o(.67, .65), _o(.74, .93));
final _bicycleA = _pose(_o(.18, .69), _o(.26, .76), _o(.52, .86),
    _o(.31, .63), _o(.20, .64), _o(.29, .64), _o(.19, .66),
    _o(.46, .66), _o(.62, .70), _o(.72, .80), _o(.92, .78));
final _bicycleB = _pose(_o(.19, .68), _o(.27, .75), _o(.52, .86),
    _o(.32, .62), _o(.21, .63), _o(.30, .63), _o(.20, .65),
    _o(.72, .80), _o(.92, .78), _o(.46, .66), _o(.62, .70));

final Map<String, List<_P>> _poses = {
  'squat': [_standSide, _squatSide],
  'jump_squat': [_squatArmsBack, _jumpArmsUp],
  'wall_sit': [_wallSitA, _wallSitB],
  'jumping_jacks': [_frontStand, _frontStar],
  'skater_hops': [_skaterA, _skaterB],
  'high_knees': [_runA, _runB],
  'pushup': [_plankHigh, _pushupLow],
  'tricep_dips': [_dipUp, _dipDown],
  'burpee': [_jumpArmsUp, _plankHigh],
  'plank': [_forearmPlankA, _forearmPlankB],
  'side_plank': [_sidePlankA, _sidePlankB],
  'mountain_climbers': [_plankHigh, _climberKnee],
  'lunges': [_standSide, _lungeDown],
  'glute_bridge': [_bridgeDown, _bridgeUp],
  'bicycle_crunch': [_bicycleA, _bicycleB],
  'superman': [_supermanDown, _supermanUp],
  'crab_walk': [_crabA, _crabB],
  'shoulder_taps': [_plankHigh, _shoulderTap],
  'rope_waves': [_ropesA, _ropesB],
  'step_jumps': [_stepCrouch, _stepLand],
  'sumo_squat': [
    _pose(_o(.50, .13), _o(.50, .25), _o(.50, .53), _o(.40, .39),
    _o(.48, .40), _o(.60, .39), _o(.52, .40), _o(.36, .73),
    _o(.26, .95), _o(.64, .73), _o(.74, .95)),
    _pose(_o(.50, .30), _o(.50, .42), _o(.50, .70), _o(.40, .55),
    _o(.48, .57), _o(.60, .55), _o(.52, .57), _o(.24, .72),
    _o(.26, .95), _o(.76, .72), _o(.74, .95)),
  ],
  'pulse_squat': [
    _pose(_o(.55, .27), _o(.50, .37), _o(.39, .62), _o(.58, .48),
    _o(.64, .40), _o(.56, .49), _o(.62, .42), _o(.58, .71),
    _o(.52, .95), _o(.56, .72), _o(.47, .95)),
    _pose(_o(.56, .35), _o(.49, .44), _o(.36, .69), _o(.59, .55),
    _o(.68, .48), _o(.57, .56), _o(.66, .50), _o(.60, .73),
    _o(.52, .95), _o(.58, .74), _o(.47, .95)),
  ],
  'bulgarian_squat': [
    _pose(_o(.52, .13), _o(.51, .25), _o(.50, .54), _o(.53, .39),
    _o(.54, .53), _o(.49, .39), _o(.48, .53), _o(.62, .74),
    _o(.62, .95), _o(.42, .72), _o(.22, .69)),
    _pose(_o(.54, .27), _o(.52, .38), _o(.48, .68), _o(.55, .52),
    _o(.56, .66), _o(.51, .52), _o(.50, .66), _o(.68, .72),
    _o(.62, .95), _o(.44, .89), _o(.22, .69)),
  ],
  'pistol_squat': [
    _pose(_o(.50, .11), _o(.50, .23), _o(.50, .52), _o(.62, .30),
    _o(.76, .30), _o(.60, .32), _o(.74, .32), _o(.66, .60),
    _o(.84, .66), _o(.50, .73), _o(.50, .95)),
    _pose(_o(.52, .36), _o(.46, .45), _o(.32, .75), _o(.60, .46),
    _o(.75, .45), _o(.58, .48), _o(.73, .47), _o(.58, .75),
    _o(.86, .76), _o(.56, .74), _o(.48, .95)),
  ],
  'goblet_squat': [
    _pose(_o(.50, .11), _o(.50, .23), _o(.50, .52), _o(.56, .40),
    _o(.60, .31), _o(.54, .41), _o(.59, .32), _o(.51, .73),
    _o(.52, .95), _o(.49, .73), _o(.47, .95)),
    _pose(_o(.57, .31), _o(.50, .40), _o(.36, .66), _o(.58, .57),
    _o(.65, .47), _o(.56, .58), _o(.64, .48), _o(.57, .69),
    _o(.52, .95), _o(.55, .71), _o(.47, .95)),
  ],
  'lateral_squat': [
    _pose(_o(.50, .18), _o(.50, .30), _o(.50, .58), _o(.40, .44),
    _o(.47, .44), _o(.60, .44), _o(.53, .44), _o(.36, .76),
    _o(.24, .95), _o(.64, .76), _o(.80, .95)),
    _pose(_o(.37, .31), _o(.36, .43), _o(.33, .70), _o(.28, .55),
    _o(.40, .54), _o(.48, .55), _o(.45, .56), _o(.20, .74),
    _o(.24, .95), _o(.56, .83), _o(.80, .95)),
  ],
  'knee_pushup': [
    _pose(_o(.84, .49), _o(.76, .54), _o(.48, .68), _o(.76, .72),
    _o(.76, .90), _o(.74, .72), _o(.73, .90), _o(.30, .89),
    _o(.14, .74), _o(.31, .88), _o(.16, .73)),
    _pose(_o(.86, .70), _o(.77, .74), _o(.49, .81), _o(.66, .80),
    _o(.76, .90), _o(.64, .81), _o(.73, .90), _o(.30, .90),
    _o(.14, .76), _o(.31, .89), _o(.16, .75)),
  ],
  'wide_pushup': [
    _pose(_o(.50, .50), _o(.50, .61), _o(.50, .70), _o(.28, .70),
    _o(.18, .90), _o(.72, .70), _o(.82, .90), _o(.45, .78),
    _o(.44, .89), _o(.55, .78), _o(.56, .89)),
    _pose(_o(.50, .70), _o(.50, .79), _o(.50, .80), _o(.22, .72),
    _o(.18, .90), _o(.78, .72), _o(.82, .90), _o(.45, .85),
    _o(.44, .90), _o(.55, .85), _o(.56, .90)),
  ],
  'diamond_pushup': [
    _pose(_o(.50, .48), _o(.50, .59), _o(.50, .69), _o(.39, .74),
    _o(.48, .90), _o(.61, .74), _o(.52, .90), _o(.43, .78),
    _o(.41, .89), _o(.57, .78), _o(.59, .89)),
    _pose(_o(.50, .68), _o(.50, .77), _o(.50, .80), _o(.26, .78),
    _o(.47, .90), _o(.74, .78), _o(.53, .90), _o(.43, .85),
    _o(.41, .90), _o(.57, .85), _o(.59, .90)),
  ],
  'incline_pushup': [
    _pose(_o(.76, .27), _o(.69, .34), _o(.46, .55), _o(.73, .50),
    _o(.77, .66), _o(.71, .50), _o(.74, .66), _o(.30, .74),
    _o(.14, .93), _o(.31, .73), _o(.16, .93)),
    _pose(_o(.82, .43), _o(.75, .49), _o(.50, .64), _o(.62, .54),
    _o(.77, .66), _o(.60, .55), _o(.74, .66), _o(.33, .79),
    _o(.14, .93), _o(.34, .78), _o(.16, .93)),
  ],
  'decline_pushup': [
    _pose(_o(.86, .50), _o(.77, .55), _o(.47, .58), _o(.77, .73),
    _o(.77, .90), _o(.75, .73), _o(.74, .90), _o(.28, .62),
    _o(.12, .65), _o(.29, .61), _o(.14, .65)),
    _pose(_o(.87, .74), _o(.78, .76), _o(.47, .69), _o(.66, .78),
    _o(.77, .90), _o(.64, .79), _o(.74, .90), _o(.28, .67),
    _o(.12, .65), _o(.29, .66), _o(.14, .65)),
  ],
  'pike_pushup': [
    _pose(_o(.68, .64), _o(.63, .55), _o(.45, .32), _o(.72, .72),
    _o(.80, .90), _o(.70, .72), _o(.77, .90), _o(.32, .61),
    _o(.18, .92), _o(.33, .60), _o(.21, .92)),
    _pose(_o(.77, .83), _o(.70, .72), _o(.47, .38), _o(.62, .76),
    _o(.80, .90), _o(.60, .77), _o(.77, .90), _o(.33, .64),
    _o(.18, .92), _o(.34, .63), _o(.21, .92)),
  ],
  'clap_pushup': [
    _pose(_o(.86, .67), _o(.77, .71), _o(.46, .75), _o(.66, .79),
    _o(.76, .90), _o(.64, .80), _o(.73, .90), _o(.28, .82),
    _o(.10, .90), _o(.29, .82), _o(.12, .90)),
    _pose(_o(.84, .34), _o(.76, .40), _o(.46, .55), _o(.83, .51),
    _o(.88, .61), _o(.81, .52), _o(.86, .62), _o(.28, .71),
    _o(.10, .88), _o(.29, .70), _o(.12, .88)),
  ],
  'spiderman_pushup': [
    _pose(_o(.84, .50), _o(.76, .55), _o(.46, .61), _o(.76, .73),
    _o(.76, .90), _o(.74, .73), _o(.73, .90), _o(.28, .75),
    _o(.10, .89), _o(.29, .74), _o(.12, .89)),
    _pose(_o(.86, .69), _o(.77, .73), _o(.46, .76), _o(.66, .79),
    _o(.76, .90), _o(.64, .80), _o(.73, .90), _o(.58, .74),
    _o(.44, .85), _o(.29, .82), _o(.12, .90)),
  ],
  'crab_toe_touch': [
    _pose(_o(.24, .52), _o(.29, .61), _o(.54, .66), _o(.26, .76),
    _o(.24, .90), _o(.29, .76), _o(.28, .90), _o(.73, .60),
    _o(.76, .90), _o(.71, .61), _o(.72, .90)),
    _pose(_o(.25, .49), _o(.30, .58), _o(.53, .65), _o(.26, .75),
    _o(.24, .90), _o(.46, .50), _o(.60, .36), _o(.64, .48),
    _o(.68, .32), _o(.70, .66), _o(.73, .90)),
  ],
  'crab_kick': [
    _pose(_o(.23, .52), _o(.28, .61), _o(.55, .62), _o(.25, .76),
    _o(.24, .90), _o(.28, .76), _o(.28, .90), _o(.75, .60),
    _o(.78, .90), _o(.73, .61), _o(.74, .90)),
    _pose(_o(.23, .50), _o(.28, .59), _o(.55, .58), _o(.24, .74),
    _o(.24, .90), _o(.27, .74), _o(.28, .90), _o(.76, .57),
    _o(.95, .50), _o(.70, .66), _o(.70, .90)),
  ],
  'crab_bridge': [
    _pose(_o(.24, .57), _o(.30, .66), _o(.52, .84), _o(.26, .78),
    _o(.24, .90), _o(.29, .78), _o(.28, .90), _o(.70, .68),
    _o(.76, .90), _o(.68, .69), _o(.72, .90)),
    _pose(_o(.17, .53), _o(.28, .58), _o(.54, .58), _o(.26, .74),
    _o(.24, .90), _o(.29, .74), _o(.28, .90), _o(.75, .60),
    _o(.76, .90), _o(.73, .61), _o(.72, .90)),
  ],
  'crab_lateral': [
    _pose(_o(.18, .53), _o(.23, .62), _o(.50, .63), _o(.20, .76),
    _o(.18, .90), _o(.23, .76), _o(.22, .90), _o(.68, .59),
    _o(.72, .90), _o(.66, .60), _o(.68, .90)),
    _pose(_o(.32, .55), _o(.37, .64), _o(.64, .68), _o(.34, .77),
    _o(.32, .90), _o(.37, .77), _o(.36, .90), _o(.82, .62),
    _o(.86, .90), _o(.74, .56), _o(.78, .82)),
  ],
  'crab_dips': [
    _pose(_o(.24, .53), _o(.29, .62), _o(.54, .66), _o(.26, .76),
    _o(.24, .90), _o(.29, .76), _o(.28, .90), _o(.74, .62),
    _o(.78, .90), _o(.72, .63), _o(.74, .90)),
    _pose(_o(.21, .66), _o(.27, .74), _o(.52, .82), _o(.14, .78),
    _o(.24, .90), _o(.17, .79), _o(.28, .90), _o(.74, .68),
    _o(.78, .90), _o(.72, .69), _o(.74, .90)),
  ],
  'palof_press': [
    _pose(_o(.52, .14), _o(.51, .26), _o(.49, .55), _o(.45, .43),
    _o(.59, .39), _o(.43, .44), _o(.57, .40), _o(.54, .74),
    _o(.54, .95), _o(.49, .75), _o(.44, .95)),
    _pose(_o(.52, .14), _o(.51, .26), _o(.49, .55), _o(.67, .34),
    _o(.82, .34), _o(.65, .35), _o(.80, .35), _o(.54, .74),
    _o(.54, .95), _o(.49, .75), _o(.44, .95)),
  ],
  'palof_hold': [
    _pose(_o(.52, .14), _o(.51, .26), _o(.49, .55), _o(.67, .33),
    _o(.82, .33), _o(.65, .34), _o(.80, .34), _o(.54, .74),
    _o(.54, .95), _o(.49, .75), _o(.44, .95)),
    _pose(_o(.52, .16), _o(.51, .28), _o(.49, .57), _o(.67, .36),
    _o(.82, .36), _o(.65, .37), _o(.80, .37), _o(.55, .75),
    _o(.54, .95), _o(.48, .76), _o(.44, .95)),
  ],
  'palof_overhead': [
    _pose(_o(.52, .16), _o(.50, .28), _o(.49, .56), _o(.46, .44),
    _o(.59, .40), _o(.44, .45), _o(.57, .41), _o(.54, .75),
    _o(.54, .95), _o(.49, .76), _o(.44, .95)),
    _pose(_o(.46, .17), _o(.50, .28), _o(.49, .56), _o(.58, .17),
    _o(.62, .05), _o(.56, .18), _o(.60, .06), _o(.54, .75),
    _o(.54, .95), _o(.49, .76), _o(.44, .95)),
  ],
  'palof_half_kneeling': [
    _pose(_o(.48, .24), _o(.48, .36), _o(.47, .66), _o(.43, .52),
    _o(.57, .49), _o(.41, .53), _o(.55, .50), _o(.68, .72),
    _o(.68, .95), _o(.44, .93), _o(.24, .93)),
    _pose(_o(.48, .24), _o(.48, .36), _o(.47, .66), _o(.64, .44),
    _o(.79, .44), _o(.62, .45), _o(.77, .45), _o(.68, .72),
    _o(.68, .95), _o(.44, .93), _o(.24, .93)),
  ],
  'palof_tall_kneeling': [
    _pose(_o(.50, .26), _o(.50, .38), _o(.50, .66), _o(.45, .54),
    _o(.59, .51), _o(.43, .55), _o(.57, .52), _o(.53, .93),
    _o(.33, .93), _o(.48, .92), _o(.29, .92)),
    _pose(_o(.50, .26), _o(.50, .38), _o(.50, .66), _o(.66, .46),
    _o(.81, .46), _o(.64, .47), _o(.79, .47), _o(.53, .93),
    _o(.33, .93), _o(.48, .92), _o(.29, .92)),
  ],
  'palof_split_stance': [
    _pose(_o(.50, .19), _o(.50, .31), _o(.49, .58), _o(.45, .47),
    _o(.59, .44), _o(.43, .48), _o(.57, .45), _o(.66, .73),
    _o(.70, .95), _o(.36, .77), _o(.22, .95)),
    _pose(_o(.50, .19), _o(.50, .31), _o(.49, .58), _o(.66, .39),
    _o(.81, .39), _o(.64, .40), _o(.79, .40), _o(.66, .73),
    _o(.70, .95), _o(.36, .77), _o(.22, .95)),
  ],
  'palof_squat': [
    _pose(_o(.55, .30), _o(.49, .39), _o(.36, .65), _o(.47, .55),
    _o(.60, .50), _o(.45, .56), _o(.58, .51), _o(.57, .70),
    _o(.52, .95), _o(.55, .72), _o(.47, .95)),
    _pose(_o(.55, .30), _o(.49, .39), _o(.36, .65), _o(.65, .46),
    _o(.80, .45), _o(.63, .47), _o(.78, .46), _o(.57, .70),
    _o(.52, .95), _o(.55, .72), _o(.47, .95)),
  ],
  'palof_march': [
    _pose(_o(.50, .12), _o(.50, .24), _o(.50, .53), _o(.66, .32),
    _o(.81, .32), _o(.64, .33), _o(.79, .33), _o(.67, .55),
    _o(.65, .77), _o(.49, .74), _o(.48, .95)),
    _pose(_o(.50, .12), _o(.50, .24), _o(.50, .53), _o(.66, .32),
    _o(.81, .32), _o(.64, .33), _o(.79, .33), _o(.52, .74),
    _o(.53, .95), _o(.66, .57), _o(.62, .79)),
  ],
};

/// Equipment drawn behind the figure, in the unit square.
enum _PropKind { box, ropes, band, weight }

class ExerciseProp {
  const ExerciseProp._(this._kind, [this._rect]);

  final _PropKind _kind;
  final Rect? _rect;
}

const Map<String, ExerciseProp> _props = {
  'step_jumps': ExerciseProp._(_PropKind.box, Rect.fromLTRB(.58, .79, .96, .96)),
  'tricep_dips': ExerciseProp._(_PropKind.box, Rect.fromLTRB(.10, .63, .36, .96)),
  'rope_waves': ExerciseProp._(_PropKind.ropes),
  'bulgarian_squat':
      ExerciseProp._(_PropKind.box, Rect.fromLTRB(.08, .71, .30, .96)),
  'incline_pushup':
      ExerciseProp._(_PropKind.box, Rect.fromLTRB(.66, .68, .96, .96)),
  'decline_pushup':
      ExerciseProp._(_PropKind.box, Rect.fromLTRB(.02, .67, .22, .96)),
  'goblet_squat': ExerciseProp._(_PropKind.weight),
  'palof_press': ExerciseProp._(_PropKind.band),
  'palof_hold': ExerciseProp._(_PropKind.band),
  'palof_overhead': ExerciseProp._(_PropKind.band),
  'palof_half_kneeling': ExerciseProp._(_PropKind.band),
  'palof_tall_kneeling': ExerciseProp._(_PropKind.band),
  'palof_split_stance': ExerciseProp._(_PropKind.band),
  'palof_squat': ExerciseProp._(_PropKind.band),
  'palof_march': ExerciseProp._(_PropKind.band),
};

/// Equipment drawn with [exerciseId], or null for bodyweight exercises.
@visibleForTesting
ExerciseProp? exercisePropFor(String exerciseId) => _props[exerciseId];

/// The two poses of [exerciseId], or null when it has no drawing.
@visibleForTesting
List<List<Offset>>? exercisePosesFor(String exerciseId) => _poses[exerciseId];

/// Looping two-pose animation of an exercise, drawn in-house as a filled
/// figure. Unknown ids fall back to a generic icon. [animating] false
/// freezes it on the first pose.
class ExercisePoseWidget extends StatefulWidget {
  const ExercisePoseWidget({
    super.key,
    required this.exerciseId,
    this.animating = true,
    this.size = 140,
  });

  final String exerciseId;
  final bool animating;
  final double size;

  @override
  State<ExercisePoseWidget> createState() => _ExercisePoseWidgetState();
}

class _ExercisePoseWidgetState extends State<ExercisePoseWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  );

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(ExercisePoseWidget old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    if (widget.animating && _poses.containsKey(widget.exerciseId)) {
      if (!_controller.isAnimating) _controller.repeat(reverse: true);
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final poses = _poses[widget.exerciseId];
    if (poses == null) {
      return Icon(Icons.fitness_center,
          key: const Key('pose-fallback'), size: widget.size * .6);
    }
    final scheme = Theme.of(context).colorScheme;
    final near = Color.lerp(scheme.primary, Colors.white, .25)!;
    final far = Color.lerp(scheme.primary, scheme.surface, .45)!;
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, __) => CustomPaint(
          key: const Key('pose-painter'),
          painter: _FigurePainter(
            poses[0],
            poses[1],
            Curves.easeInOut.transform(_controller.value),
            near,
            far,
            _props[widget.exerciseId],
          ),
        ),
      ),
    );
  }
}

class _FigurePainter extends CustomPainter {
  _FigurePainter(this.a, this.b, this.t, this.near, this.far, this.prop);

  final _P a;
  final _P b;
  final double t;
  final Color near;
  final Color far;
  final ExerciseProp? prop;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    Offset j(int i) {
      final p = Offset.lerp(a[i], b[i], t)!;
      return Offset(p.dx * size.width, p.dy * size.height);
    }

    final head = j(0), neck = j(1), hip = j(2);
    final elbowN = j(3), handN = j(4), elbowF = j(5), handF = j(6);
    final kneeN = j(7), footN = j(8), kneeF = j(9), footF = j(10);

    Paint limb(Color color, double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = width * s;

    void chain(List<Offset> points, Color color, double width) {
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (final p in points.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(path, limb(color, width));
    }

    // Soft ground shadow under the lowest point.
    final lowest = [footN, footF, handN, handF, hip, head]
        .map((p) => p.dy)
        .reduce((x, y) => x > y ? x : y);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width / 2, lowest + .035 * s),
        width: .62 * s,
        height: .05 * s,
      ),
      Paint()
        ..color = Colors.black.withValues(alpha: .22)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, .02 * s),
    );

    _paintProp(canvas, size, s, handN, handF);

    // Far limbs first, darker, so the body reads in depth.
    chain([hip, kneeF, footF], far, .105);
    chain([neck, elbowF, handF], far, .08);
    // Torso as a tapered capsule: wider at the chest.
    final chest = Offset.lerp(neck, hip, .3)!;
    chain([neck, chest], near, .17);
    chain([chest, hip], near, .145);
    // Near limbs.
    chain([hip, kneeN, footN], near, .11);
    chain([neck, elbowN, handN], near, .085);
    // Head.
    canvas.drawCircle(head, .08 * s, Paint()..color = near);
  }

  void _paintProp(
      Canvas canvas, Size size, double s, Offset handN, Offset handF) {
    final p = prop;
    if (p == null) return;
    final equipment = Color.lerp(far, Colors.black, .35)!;
    switch (p._kind) {
      case _PropKind.box:
        final r = p._rect!;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTRB(r.left * size.width, r.top * size.height,
                r.right * size.width, r.bottom * size.height),
            Radius.circular(.03 * s),
          ),
          Paint()..color = equipment,
        );
        break;
      case _PropKind.band:
        // Post behind the figure and a band from it to the hands.
        final post = Offset(size.width * .05, size.height * .42);
        final stroke = Paint()
          ..color = equipment
          ..strokeCap = StrokeCap.round
          ..strokeWidth = .045 * s;
        canvas.drawLine(Offset(post.dx, size.height * .25),
            Offset(post.dx, size.height * .96), stroke);
        canvas.drawLine(post, Offset.lerp(handN, handF, .5)!,
            stroke..strokeWidth = .022 * s);
        break;
      case _PropKind.weight:
        canvas.drawCircle(
          Offset.lerp(handN, handF, .5)!,
          .085 * s,
          Paint()..color = equipment,
        );
        break;
      case _PropKind.ropes:
        // One rope per hand, waving towards an anchor on the right.
        final anchor = Offset(size.width * .99, size.height * .62);
        for (final (hand, color, phase) in [
          (handF, equipment, 1.0),
          (handN, Color.lerp(near, Colors.black, .3)!, -1.0),
        ]) {
          final mid = Offset.lerp(hand, anchor, .5)!;
          final amp = .09 * s * phase * (t * 2 - 1);
          final path = Path()
            ..moveTo(hand.dx, hand.dy)
            ..quadraticBezierTo(
              Offset.lerp(hand, mid, .5)!.dx,
              Offset.lerp(hand, mid, .5)!.dy - amp,
              mid.dx,
              mid.dy,
            )
            ..quadraticBezierTo(
              Offset.lerp(mid, anchor, .5)!.dx,
              Offset.lerp(mid, anchor, .5)!.dy + amp,
              anchor.dx,
              anchor.dy,
            );
          canvas.drawPath(
            path,
            Paint()
              ..color = color
              ..style = PaintingStyle.stroke
              ..strokeWidth = .035 * s
              ..strokeCap = StrokeCap.round,
          );
        }
        break;
    }
  }

  @override
  bool shouldRepaint(_FigurePainter old) =>
      old.t != t || old.near != near || old.far != far || old.a != a;
}
