/**
 * ═══════════════════════════════════════════════════════════════════
 *  06_behaviors.sysml — Behavioral Models
 * ═══════════════════════════════════════════════════════════════════
 *
 *  A. State Machine — DroneFlightModes (full lifecycle)
 *  B. Action Flow — ISRMissionSequence (fork/join)
 *  C. Use Cases — ISR mission stakeholder use cases
 *  D. Supplemental — target detection and handoff flow
 *
 *  SysML v2 def-vs-feature rules applied throughout:
 *  - trigger / entry action / do action → reference features (action)
 *  - action typing in flows → reference types (action def)
 *  - subject / actor in use cases → reference types (part def)
 *  - one entry action, one do action per state max
 * ═══════════════════════════════════════════════════════════════════
 */

package ISRDroneBehaviors {

    public import ScalarValues::*;
    public import ISRDronePhysical::*;
    public import ISRDroneInterfaces::*;

    item def clearanceReceived;
    item def altitudeReached;
    item def waypointReached;
    item def missionComplete;
    item def repositionRequired;
    item def baseApproach;
    item def touchdown;
    item def criticalFailure;
    item def dataLinkLost;
    item def dataLinkRestored;
    item def goAround;
    item def lowBatteryWarning;

    /* ══════════════════════════════════════════════════════════════
     *  A. STATE MACHINE — Flight Mode Controller
     * ══════════════════════════════════════════════════════════════ */

    state def DroneFlightModes {

        entry; then PreFlight;

        state PreFlight {
            doc /* Pre-flight: BIT, INS alignment, data link
                   established, battery SOC verified. */
            entry action performBIT;
            do action preFlightChecks : PreFlightChecks;
        }
        transition PreFlight_to_TakeOff
            first PreFlight
            accept clearanceReceived : clearanceReceived
            then TakeOff;

        state TakeOff {
            doc /* Autonomous or supervised takeoff and climb
                   to transit altitude. */
            entry action setTakeoffPower;
            do action monitorClimbRate;
        }
        transition TakeOff_to_Ingress
            first TakeOff
            accept altitudeReached : altitudeReached
            then Ingress;

        state Ingress {
            doc /* Transit to area of operations at mission
                   altitude and cruise speed. */
            entry action engageCruiseAutopilot;
            do action navigateRoute;
        }
        transition Ingress_to_Loiter
            first Ingress
            accept waypointReached : waypointReached
            then Loiter;

        state Loiter {
            doc /* On-station ISR collection orbit. Sensors active,
                   data exfiltrating, battery state monitored. */
            entry action activatePayloadSensors;
            do action loiterOperations : LoiterOperations;
        }
        transition Loiter_to_Egress
            first Loiter
            accept missionComplete : missionComplete
            then Egress;

        transition Loiter_to_Ingress
            first Loiter
            accept repositionRequired : repositionRequired
            then Ingress;

        state Egress {
            doc /* Transit back to recovery base. Sensors stowed. */
            entry action stowPayload;
            do action navigateReturnRoute;
        }
        transition Egress_to_Landing
            first Egress
            accept baseApproach : baseApproach
            then Landing;

        state Landing {
            doc /* Approach and touchdown — autoland or supervised. */
            entry action configureApproach;
            do action executeAutoland;
        }
        transition Landing_to_PostFlight
            first Landing
            accept touchdown : touchdown
            then PostFlight;

        state PostFlight {
            doc /* Power down, data download, maintenance logging. */
            entry action shutdownMotor;
            do action postFlightOps : PostFlightOps;
        }

        /* ── Emergency Return-to-Base ── */
        state EmergencyRTB {
            doc /* Autonomous emergency return on data link loss,
                   low battery, or critical failure. Non-essential
                   loads shed to extend range. */
            entry action emergencyInit : EmergencyInit;
            do action emergencyTransit : EmergencyTransit;
        }

        // Abort transitions from every operational state
        transition TakeOff_abort
            first TakeOff 
            accept criticalFailure : criticalFailure
            then EmergencyRTB;

        transition Ingress_abort
            first Ingress 
            accept dataLinkLost : dataLinkLost
            then EmergencyRTB;

        transition Loiter_abort
            first Loiter 
            accept dataLinkLost : dataLinkLost
            then EmergencyRTB;

        transition Loiter_lowBattery
            first Loiter 
            accept lowBatteryWarning : lowBatteryWarning
            then EmergencyRTB;

        transition Egress_abort
            first Egress 
            accept criticalFailure : criticalFailure
            then EmergencyRTB;

        transition Landing_abort
            first Landing 
            accept goAround : goAround
            then EmergencyRTB;

        // Recovery: link restored → resume landing
        transition EmergencyRTB_to_Landing
            first EmergencyRTB 
            accept dataLinkRestored : dataLinkRestored
            then Landing;
    }

    /* ── Trigger actions (features — triggers require features) ── */
    action clearanceReceived;
    action altitudeReached;
    action waypointReached;
    action missionComplete;
    action repositionRequired;
    action baseApproach;
    action touchdown;
    action criticalFailure;
    action dataLinkLost;
    action dataLinkRestored;
    action goAround;
    action lowBatteryWarning;

    /* ── Entry / Do actions (features — states reference features) ── */
    action performBIT;
    action setTakeoffPower;
    action monitorClimbRate;
    action engageCruiseAutopilot;
    action navigateRoute;
    action activatePayloadSensors;
    action stowPayload;
    action navigateReturnRoute;
    action configureApproach;
    action executeAutoland;
    action shutdownMotor;

    /* ── Composite action defs (wrapping concurrent sub-activities) ── */

    action def PreFlightChecks {
        action alignINS;
        action establishDataLink;
        action verifyBatterySOC;
    }

    action def LoiterOperations {
        action performISRScan;
        action exfiltrateData;
        action monitorBatteryState;
    }

    action def PostFlightOps {
        action downloadMissionData;
        action logMaintenanceStatus;
    }

    action def EmergencyInit {
        action shedNonEssentialLoad;
        action activateEmergencyTransponder;
    }

    action def EmergencyTransit {
        action navigateEmergencyRoute;
        action broadcastEmergencyTelemetry;
    }

    action def EngageCruiseAutopilot;

    /* ══════════════════════════════════════════════════════════════
     *  B. ACTION FLOW — ISR Mission Sequence (fork/join)
     * ══════════════════════════════════════════════════════════════ */

    action def ISRMissionSequence {

        action preMissionBriefing : PreMissionBriefing;
        succession first preMissionBriefing then uploadFlightPlan;

        action uploadFlightPlan : UploadFlightPlan;
        succession first uploadFlightPlan then executeSystemChecks;

        action executeSystemChecks : ExecuteSystemChecks;
        succession first executeSystemChecks then takeoff;

        action takeoff : ExecuteTakeoff;
        succession first takeoff then forkNode;

        // Fork: navigate and activate payload concurrently
        fork forkNode;

        action navigateToAO : NavigateToAreaOfOperation;
        action activatePayload : ActivateISRPayload;

        // Join: both must complete before surveillance
        join joinNode;
        succession first navigateToAO then joinNode;
        succession first activatePayload then joinNode;
        succession first joinNode then conductSurveillance;

        action conductSurveillance : ConductSurveillance;
        succession first conductSurveillance then exfilData;

        action exfilData : ExfiltrateCollectedData;
        succession first exfilData then rtb;

        action rtb : ReturnToBase;
        succession first rtb then postMissionDebrief;

        action postMissionDebrief : PostMissionDebrief;
    }

    /* Action defs used as types in the mission sequence flow */
    action def PreMissionBriefing;
    action def UploadFlightPlan;
    action def ExecuteSystemChecks;
    action def ExecuteTakeoff;
    action def NavigateToAreaOfOperation;
    action def ActivateISRPayload;
    action def ConductSurveillance;
    action def ExfiltrateCollectedData;
    action def ReturnToBase;
    action def PostMissionDebrief;

    /* ══════════════════════════════════════════════════════════════
     *  C. USE CASES — ISR Mission Stakeholder Use Cases
     * ══════════════════════════════════════════════════════════════
     *
     *  Each use case def declares its own subject as the first
     *  input parameter (required by spec). The top-level
     *  ISRMissionUseCases aggregates them as typed usages.
     * ══════════════════════════════════════════════════════════════ */

    /* Actor part defs — used as types for actor declarations */
    part def GroundControlOperator;
    part def IntelligenceAnalyst;
    part def MissionPlanner;

    /* Included/extended use case defs (declared first — no subject
       needed on leaf use cases that have no actors) */
    use case def EstablishOrbit;
    use case def CollectFullMotionVideo;
    use case def PrioritizeDataQueue;
    use case def LoadFlightPlan;
    use case def DynamicReroute;
    use case def DetectLinkLoss;
    use case def ActivateContingencyRoute;
    use case def OperatorOverride;

    /* Individual mission use case defs — each with subject + actors */

    use case def ConductPersistentSurveillance {
        doc /* UC-001: Persistent wide-area surveillance. */
        subject drone : ISRDrone;
        actor operator : GroundControlOperator;
        actor intel : IntelligenceAnalyst;

        include use case establishOrbit : EstablishOrbit;
        include use case collectFMV : CollectFullMotionVideo;
    }

    use case def TransmitCollectedIntel {
        doc /* UC-002: Near-real-time intel transmission. */
        subject drone : ISRDrone;
        actor operator : GroundControlOperator;
        actor intel : IntelligenceAnalyst;

        include use case prioritizeDataQueue : PrioritizeDataQueue;
    }

    use case def ExecuteAutonomousWaypoints {
        doc /* UC-003: Autonomous waypoint navigation. */
        subject drone : ISRDrone;
        actor operator : GroundControlOperator;
        actor mission : MissionPlanner;

        include use case loadFlightPlan : LoadFlightPlan;
        include use case dynamicReroute : DynamicReroute;
    }

    use case def PerformEmergencyRTB {
        doc /* UC-004: Auto-RTB on link loss or low battery. */
        subject drone : ISRDrone;
        actor operator : GroundControlOperator;

        include use case detectLinkLoss : DetectLinkLoss;
        include use case activateContingencyRoute : ActivateContingencyRoute;
        include use case operatorOverride : OperatorOverride;
    }

    /* Top-level use case aggregation */
    use case def ISRMissionUseCases {
        subject drone : ISRDrone;

        actor operator : GroundControlOperator;
        actor intel : IntelligenceAnalyst;
        actor mission : MissionPlanner;

        use case conductPersistentSurveillance : ConductPersistentSurveillance;
        use case transmitCollectedIntel : TransmitCollectedIntel;
        use case executeAutonomousWaypoints : ExecuteAutonomousWaypoints;
        use case performEmergencyRTB : PerformEmergencyRTB;
    }

    /* ══════════════════════════════════════════════════════════════
     *  D. SUPPLEMENTAL — Target Detection & Handoff Flow
     * ══════════════════════════════════════════════════════════════ */

    action def TargetDetectionAndHandoff {

        action detectTarget : DetectTarget;
        succession first detectTarget then classifyTarget;

        action classifyTarget : ClassifyTarget;
        succession first classifyTarget then trackAndReport;

        action trackAndReport : TrackAndReport;
        succession first trackAndReport then handoffToAnalyst;

        action handoffToAnalyst : HandoffToAnalyst;
    }

    action def DetectTarget;
    action def ClassifyTarget;
    action def TrackAndReport;
    action def HandoffToAnalyst;
}
