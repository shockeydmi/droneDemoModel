/**
 * ═══════════════════════════════════════════════════════════════════
 *  01_requirements.sysml — Stakeholder & System Requirements
 * ═══════════════════════════════════════════════════════════════════
 */

package ISRDroneRequirements {

    public import ScalarValues::*;

    metadata def RequirementPriority {
        attribute priority : String;
        attribute source : String;
    }

    /* ── Stakeholder Requirements ── */

    @RequirementPriority { priority = "Critical"; source = "CONOPS v2.3"; }
    requirement def StakeholderEndurance {
        doc /* The ISR drone shall provide a minimum of 6 hours
               continuous airborne endurance for persistent
               surveillance over the area of operations. */
    }

    @RequirementPriority { priority = "Critical"; source = "CONOPS v2.3"; }
    requirement def StakeholderRealTimeVideo {
        doc /* The system shall provide real-time full-motion video
               to the GCS with latency not exceeding 2 seconds. */
    }

    @RequirementPriority { priority = "High"; source = "Operator Feedback"; }
    requirement def StakeholderAutonomousOps {
        doc /* The drone shall be capable of autonomous waypoint
               navigation including takeoff and landing. */
    }

    @RequirementPriority { priority = "High"; source = "Intel Community"; }
    requirement def StakeholderMultiIntPayload {
        doc /* The payload bay shall accommodate at least two
               distinct intelligence collection modalities. */
    }

    @RequirementPriority { priority = "Critical"; source = "Safety Board"; }
    requirement def StakeholderEmergencyRTB {
        doc /* The drone shall execute autonomous emergency RTB
               upon loss of data link or critical system failure. */
    }

    /* ── System-Level Requirements ── */

    @RequirementPriority { priority = "Critical"; source = "SRD-001"; }
    requirement def SysReqEndurance {
        doc /* SYS-001: Sustain level flight at mission altitude
               for not less than 6 hours with standard payload. */
        attribute minEndurance_hr : Real = 6.0;
    }
    requirement sysEndurance : SysReqEndurance;

    @RequirementPriority { priority = "Critical"; source = "SRD-002"; }
    requirement def SysReqCeiling {
        doc /* SYS-002: Maximum operating altitude not less than
               6,000 meters (20,000 feet) MSL. */
        attribute maxAltitude_m : Real = 6000.0;
    }
    requirement sysCeiling : SysReqCeiling;

    @RequirementPriority { priority = "Critical"; source = "SRD-003"; }
    requirement def SysReqMTOW {
        doc /* SYS-003: Maximum takeoff weight shall not exceed 250 kg. */
        attribute maxMTOW_kg : Real = 250.0;
    }
    requirement sysMTOW : SysReqMTOW;

    @RequirementPriority { priority = "Critical"; source = "SRD-004"; }
    requirement def SysReqVideoLatency {
        doc /* SYS-004: End-to-end video latency from sensor capture
               to GCS display shall not exceed 2000 milliseconds. */
        attribute maxLatency_ms : Real = 2000.0;
    }
    requirement sysVideoLatency : SysReqVideoLatency;

    @RequirementPriority { priority = "High"; source = "SRD-005"; }
    requirement def SysReqDataLinkRange {
        doc /* SYS-005: Reliable two-way communication at 150 km
               line-of-sight and BLOS via SATCOM. */
        attribute losRange_km : Real = 150.0;
    }
    requirement sysDataLinkRange : SysReqDataLinkRange;

    @RequirementPriority { priority = "Critical"; source = "SRD-006"; }
    requirement def SysReqRedundantPower {
        doc /* SYS-006: Reserve battery capacity sufficient for
               30 minutes of flight following primary pack failure. */
        attribute reserveDuration_min : Real = 30.0;
    }
    requirement sysRedundantPower : SysReqRedundantPower;

    @RequirementPriority { priority = "High"; source = "SRD-007"; }
    requirement def SysReqCruiseSpeed {
        doc /* SYS-007: Sustain cruise speed of not less than
               120 km/h at mission altitude. */
        attribute minCruiseSpeed_kph : Real = 120.0;
    }
    requirement sysCruiseSpeed : SysReqCruiseSpeed;

    @RequirementPriority { priority = "Critical"; source = "SRD-008"; }
    requirement def SysReqEmergencyRTB {
        doc /* SYS-008: Upon loss of primary data link exceeding
               60 seconds, autonomously initiate RTB. */
        attribute linkLossTimeout_s : Real = 60.0;
    }
    requirement sysEmergencyRTB : SysReqEmergencyRTB;
}
