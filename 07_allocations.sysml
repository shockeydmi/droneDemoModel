/**
 * ═══════════════════════════════════════════════════════════════════
 *  07_allocations.sysml — Function-to-Physical Allocations
 * ═══════════════════════════════════════════════════════════════════
 *
 *  Maps behavioral actions to physical elements and establishes
 *  requirement satisfaction relationships.
 *
 *  SysML v2 def-vs-feature rules applied:
 *  - allocation def end → types (action def, part def) are correct
 *    because allocation defs define type-level relationships
 *  - satisfy ... by → requires features (instances), not defs,
 *    so local part/state usages are declared as targets
 * ═══════════════════════════════════════════════════════════════════
 */

package ISRDroneAllocations {

    public import ScalarValues::*;
    public import ISRDronePhysical::*;
    public import ISRDroneInterfaces::*;
    public import ISRDroneBehaviors::*;
    public import ISRDroneRequirements::*;
    public import ISRDronePayload::*;
    public import ISRDronePower::*;

    /* ══════════════════════════════════════════════════════════════
     *  FUNCTION-TO-PHYSICAL ALLOCATIONS
     *
     *  allocation def establishes a type-level mapping, so
     *  end action : <ActionDef> and end part : <PartDef> are
     *  correct here — these are types, not instances.
     * ══════════════════════════════════════════════════════════════ */

    /* ── Flight Management ── */
    allocation def FlightManagementAllocation {
        doc /* Waypoint navigation allocated to FMC. */
        end action navigateRoute : NavigateToAreaOfOperation;
        end part computer : FlightManagementComputer;
    }

    allocation def AutopilotAllocation {
        doc /* Cruise autopilot allocated to FMC. */
        end action autopilot : EngageCruiseAutopilot;
        end part computer : FlightManagementComputer;
    }

    allocation def MissionPlanningAllocation {
        doc /* Flight plan management allocated to FMC. */
        end action planning : UploadFlightPlan;
        end part computer : FlightManagementComputer;
    }

    allocation def EmergencyNavAllocation {
        doc /* Emergency RTB navigation allocated to FMC.
               Safety-critical: must execute without data link. */
        end action emergencyNav : EmergencyTransit;
        end part computer : FlightManagementComputer;
    }

    allocation def BITAllocation {
        doc /* Built-in test orchestration allocated to FMC. */
        end action bit : PreFlightChecks;
        end part computer : FlightManagementComputer;
    }

    /* ── ISR Sensor Processing ── */
    allocation def TargetDetectionAllocation {
        doc /* ATR processing allocated to EO/IR image processor. */
        end action detection : DetectTarget;
        end part processor : ImageProcessor;
    }

    allocation def TargetClassificationAllocation {
        doc /* Target classification allocated to mission processor. */
        end action classification : ClassifyTarget;
        end part processor : MissionProcessor;
    }

    allocation def SurveillanceAllocation {
        doc /* ISR scan execution allocated to EO/IR turret. */
        end action scan : LoiterOperations;
        end part sensor : EO_IR_Turret;
    }

    /* ── Data Link ── */
    allocation def DataExfiltrationAllocation {
        doc /* Data exfiltration allocated to CDL modem. */
        end action exfil : ExfiltrateCollectedData;
        end part modem : CDL_Modem;
    }

    allocation def TelemetryAllocation {
        doc /* Emergency telemetry allocated to IFF transponder. */
        end action telemetry : EmergencyTransit;
        end part transponder : IFF_Transponder;
    }

    /* ── Navigation Sensors ── */
    allocation def INSAllocation {
        doc /* Navigation solution allocated to INS + GPS. */
        end action navigation : NavigateToAreaOfOperation;
        end part inu : InertialNavigationUnit;
    }

    allocation def AltitudeAllocation {
        doc /* Altitude monitoring allocated to dual altimeters. */
        end action altMonitor : ExecuteTakeoff;
        end part altimeters : Altimeter;
    }

    /* ══════════════════════════════════════════════════════════════
     *  REQUIREMENT SATISFACTION
     *
     *  satisfy ... by requires features (instances), not defs.
     *  Local part/state usages declared here serve as the
     *  satisfying feature references.
     * ══════════════════════════════════════════════════════════════ */

    part isrDrone : ISRDrone;
    part dataLinkSystem : DataLinkSystem;
    part widebandCDLSystem : WidebandCDLSystem;
    part reserveBattery : BatteryPack;
    state flightModes : DroneFlightModes;

    satisfy ISRDroneRequirements::sysEndurance by isrDrone {
        doc /* maxEndurance = 7 hr satisfies >= 6 hr requirement. */
    }

    satisfy ISRDroneRequirements::sysCeiling by isrDrone {
        doc /* ceiling = 6,100 m satisfies >= 6,000 m requirement. */
    }

    satisfy ISRDroneRequirements::sysMTOW by isrDrone {
        doc /* mtow = 220 kg satisfies <= 250 kg requirement. */
    }

    satisfy ISRDroneRequirements::sysVideoLatency by dataLinkSystem {
        doc /* Wideband CDL satisfies <= 2,000 ms latency. */
    }

    satisfy ISRDroneRequirements::sysDataLinkRange by widebandCDLSystem {
        doc /* CDL LOS + SATCOM BLOS satisfies 150 km range. */
    }

    satisfy ISRDroneRequirements::sysRedundantPower by reserveBattery {
        doc /* Reserve BatteryPack provides >= 30 min backup. */
    }

    satisfy ISRDroneRequirements::sysCruiseSpeed by isrDrone {
        doc /* cruiseSpeed = 130 km/h satisfies >= 120 km/h. */
    }

    satisfy ISRDroneRequirements::sysEmergencyRTB by flightModes {
        doc /* EmergencyRTB state with dataLinkLost trigger
               satisfies autonomous RTB requirement. */
    }

    /* ══════════════════════════════════════════════════════════════
     *  ALLOCATION SUMMARY (documentation)
     * ══════════════════════════════════════════════════════════════ */

    /**
     * ┌──────────────────────────────┬──────────────────────────────┐
     * │  Function                    │  Physical Element            │
     * ├──────────────────────────────┼──────────────────────────────┤
     * │  NavigateToAO                │  FlightManagementComputer    │
     * │  EngageCruiseAutopilot       │  FlightManagementComputer    │
     * │  UploadFlightPlan            │  FlightManagementComputer    │
     * │  EmergencyTransit            │  FlightManagementComputer    │
     * │  PreFlightChecks (BIT)       │  FlightManagementComputer    │
     * │  DetectTarget (ATR)          │  ImageProcessor (EO/IR)      │
     * │  ClassifyTarget              │  MissionProcessor            │
     * │  LoiterOperations (scan)     │  EO_IR_Turret                │
     * │  ExfiltrateCollectedData     │  CDL_Modem                   │
     * │  EmergencyTransit (telemetry)│  IFF_Transponder             │
     * │  NavigateToAO (INS)          │  InertialNavigationUnit      │
     * │  ExecuteTakeoff (alt)        │  Altimeter [2]               │
     * └──────────────────────────────┴──────────────────────────────┘
     *
     * ┌──────────────────────────────┬──────────────────────────────┐
     * │  Requirement                 │  Satisfying Element          │
     * ├──────────────────────────────┼──────────────────────────────┤
     * │  SYS-001 Endurance >= 6 hr   │  isrDrone (7 hr)             │
     * │  SYS-002 Ceiling >= 6,000 m  │  isrDrone (6,100 m)          │
     * │  SYS-003 MTOW <= 250 kg      │  isrDrone (220 kg)           │
     * │  SYS-004 Latency <= 2,000 ms │  dataLinkSystem              │
     * │  SYS-005 Range 150 km LOS    │  widebandCDLSystem           │
     * │  SYS-006 Reserve >= 30 min   │  reserveBattery              │
     * │  SYS-007 Cruise >= 120 km/h  │  isrDrone (130 km/h)         │
     * │  SYS-008 Auto-RTB on loss    │  flightModes (FSM)           │
     * └──────────────────────────────┴──────────────────────────────┘
     */
}
