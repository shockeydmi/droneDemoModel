/**
 * ═══════════════════════════════════════════════════════════════════
 *  Military ISR/Reconnaissance Drone — SysML v2 Showcase Model
 * ═══════════════════════════════════════════════════════════════════
 *
 *  Federation Root Package
 *
 *  Battery-electric ISR drone (~220 kg MTOW, Group 3 UAS class).
 *  Imports all domain packages, instantiates the top-level system,
 *  and wires inter-subsystem connections.
 *
 *  Rendering Target : SySIDE for VS Code (syside-for-vscode)
 *  Spec Compliance  : OMG SysML v2
 *  Classification   : UNCLASSIFIED // DEMO MODEL
 * ═══════════════════════════════════════════════════════════════════
 */

metadata def ClassificationMetadata {
    attribute level : ScalarValues::String;
    attribute caveat : ScalarValues::String;
}

package DroneISR_Master {

    public import ISRDroneRequirements::*;
    public import ISRDronePhysical::*;
    public import ISRDroneInterfaces::*;
    public import ISRDronePower::*;
    public import ISRDronePayload::*;
    public import ISRDroneBehaviors::*;
    public import ISRDroneAllocations::*;
    public import ScalarValues::*;
    public import SI::*;

    /* Top-level system instance */
    part isrDrone : ISRDrone {

        // Power distribution to propulsion
        connect powerSystem.pdu.propulsionSupplyPort to propulsionSystem.powerIn;

        // Power distribution to avionics
        connect powerSystem.pdu.avionicsSupplyPort to avionicsSystem.powerIn;

        // Power distribution to payload
        connect powerSystem.pdu.payloadSupplyPort to payloadBay.powerIn;

        // Power distribution to data link
        connect powerSystem.pdu.dataLinkSupplyPort to dataLinkSystem.powerIn;

        // Payload video to data link for exfiltration
        connect payloadBay.videoOut to dataLinkSystem.videoIn;

        // Avionics nav data to data link
        connect avionicsSystem.navDataOut to dataLinkSystem.telemetryIn;

        // Data link command uplink to avionics
        connect dataLinkSystem.commandOut to avionicsSystem.commandIn;
    }

    // GCS is external to the air vehicle
    ref part gcs : GroundControlStation[1];
}

/**
 * ═══════════════════════════════════════════════════════════════════
 *  MODEL NAVIGATOR
 * ═══════════════════════════════════════════════════════════════════
 *
 *  00_drone_master.sysml  ← Federation root (this file)
 *  01_requirements.sysml  ← Stakeholder & system requirements
 *  02_physical_structure.sysml ← Part/port/value decomposition
 *  03_interfaces.sysml    ← Port defs, interface defs, flow items
 *  04_power_and_thermal.sysml ← Battery system & power budget
 *  05_payload.sysml       ← EO/IR, SAR, SIGINT & variation points
 *  06_behaviors.sysml     ← State machine, action flow, use cases
 *  07_allocations.sysml   ← Function-to-physical & satisfaction
 * ═══════════════════════════════════════════════════════════════════
 */
