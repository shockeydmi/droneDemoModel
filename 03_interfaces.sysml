/**
 * ═══════════════════════════════════════════════════════════════════
 *  03_interfaces.sysml — Interface Definitions & Port Typing
 * ═══════════════════════════════════════════════════════════════════
 *
 *  All port defs use explicit directional pairs (supply/consume,
 *  source/sink) so that flow statements never hit "incompatible
 *  direction" errors. This package has no dependencies on physical
 *  structure — it is the leaf dependency for the entire model.
 * ═══════════════════════════════════════════════════════════════════
 */

package ISRDroneInterfaces {

    public import ScalarValues::*;
    public import SI::*;

    /* ══════════════════════════════════════════════════════════════
     *  ITEM DEFINITIONS — Flow Items
     * ══════════════════════════════════════════════════════════════ */

    item def ElectricalPower {
        attribute voltage : Real;              // V
        attribute maxCurrent : Real;           // A
    }

    item def VideoStream {
        attribute resolution : String = "4K";
        attribute frameRate : Real = 30.0;     // fps
        attribute encoding : String = "H.265";
        attribute bitRate : Real = 45.0;       // Mbps
    }

    item def NavData {
        attribute updateRate : Real = 50.0;    // Hz
        attribute protocol : String = "STANAG 4586";
    }

    item def CommandSignal {
        attribute protocol : String = "STANAG 4586 Level 4";
        attribute encrypted : Boolean = true;
    }

    item def RadarData {
        attribute resolution : Real = 0.3;     // m
        attribute dataRate : Real = 120.0;     // Mbps
    }

    item def RFSignal {
        attribute frequencyBand : String;
        attribute power : Real;                // dBm
    }

    item def TelemetryData {
        attribute protocol : String = "STANAG 4586";
        attribute updateRate : Real = 10.0;    // Hz
    }

    item def ControlBusData {
        attribute busSpeed : Real = 1.0;       // Mbps
        attribute protocol : String = "MIL-STD-1553B";
    }

    item def ThrustForce {
        attribute maxThrust : Real;            // N
    }

    /* ══════════════════════════════════════════════════════════════
     *  PORT DEFINITIONS — Directional Pairs
     *
     *  Every port that participates in a flow uses a matching
     *  out/in pair so the flow direction is always compatible.
     * ══════════════════════════════════════════════════════════════ */

    /* ── Power ── */
    port def PowerSupplyPort {
        out item powerOut : ElectricalPower;
    }

    port def PowerConsumePort {
        in item powerIn : ElectricalPower;
    }

    /* ── Video ── */
    port def VideoSourcePort {
        out item videoOut : VideoStream;
    }

    port def VideoSinkPort {
        in item videoIn : VideoStream;
    }

    /* ── Navigation & Telemetry ── */
    port def NavDataPort {
        inout item navData : NavData;
    }

    port def TelemetryPort {
        out item telemetryOut : TelemetryData;
    }

    /* ── Command ── */
    port def CommandPort {
        inout item commandSignal : CommandSignal;
    }

    /* ── Radar ── */
    port def RadarDataPort {
        out item radarDataOut : RadarData;
    }

        port def RadarDataPort {
        in item radarDataIn : RadarData;
    }

    /* ── RF ── */
    port def RF_Port {
        inout item rfSignal : RFSignal;
    }

    /* ── Propulsion ── */
    port def ThrustPort {
        out item thrustOutput : ThrustForce;
    }

    /* ── Avionics Bus ── */
    port def ControlBusPort {
        inout item busData : ControlBusData;
    }

    /* ══════════════════════════════════════════════════════════════
     *  INTERFACE DEFINITIONS — Typed Connections with Flows
     * ══════════════════════════════════════════════════════════════ */

    interface def PowerInterface {
        end supplierPort : PowerSupplyPort;
        end consumerPort : PowerConsumePort;
        flow of ElectricalPower from supplierPort.powerOut to consumerPort.powerIn;
    }

    interface def VideoDataInterface {
        end source : VideoSourcePort;
        end sink : VideoSinkPort;
        flow of VideoStream from source.videoOut to sink.videoIn;
    }

    interface def NavDataInterface {
        end avionicsEnd : NavDataPort;
        end dataLinkEnd : NavDataPort;
        flow of NavData from avionicsEnd.navData to dataLinkEnd.navData;
    }

    interface def CommandInterface {
        end uplinkEnd : CommandPort;
        end avionicsEnd : CommandPort;
        flow of CommandSignal from uplinkEnd.commandSignal to avionicsEnd.commandSignal;
    }

    interface def ControlBusInterface {
        end deviceA : ControlBusPort;
        end deviceB : ControlBusPort;
        flow of ControlBusData from deviceA.busData to deviceB.busData;
    }

    interface def RadarDataInterface {
        end radarEnd : RadarDataPort;
        end processorEnd : RadarDataPort;
        flow of RadarData from radarEnd.radarDataOut to processorEnd.radarDataIn;
    }
}
