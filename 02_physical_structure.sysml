/**
 * ═══════════════════════════════════════════════════════════════════
 *  02_physical_structure.sysml — Physical Decomposition
 * ═══════════════════════════════════════════════════════════════════
 *
 *  Battery-electric ISR drone (~220 kg MTOW, 7.2 m wingspan).
 *  Demonstrates multiplicities, redefines, subsets, typed ports.
 *
 *  Lessons applied:
 *  - Attributes left unbound in base defs when specializations
 *    will set them (avoids "cannot override binding" errors).
 *  - All ports use directional pairs from 03_interfaces.sysml
 *    (avoids "incompatible direction" errors in flows).
 * ═══════════════════════════════════════════════════════════════════
 */

package ISRDronePhysical {

    public import ScalarValues::*;
    public import SI::*;
    public import ISRDroneInterfaces::*;

    /* ══════════════════════════════════════════════════════════════
     *  BASE MISSION DRONE (for redefine demo)
     * ══════════════════════════════════════════════════════════════ */

    part def MissionDrone {
        attribute mtow : Real;
        attribute wingspan : Real;
        attribute maxEndurance : Real;

        part airframe : Airframe[1];
        part propulsionSystem : PropulsionSystem[1];
        part avionicsSystem : AvionicsSystem[1];
        part payloadBay : PayloadBay[1];
        part powerSystem : PowerSystem[1];
        part dataLinkSystem : DataLinkSystem[1];
    }

    /* ══════════════════════════════════════════════════════════════
     *  ISR DRONE — Specialization with redefines
     * ══════════════════════════════════════════════════════════════ */

    part def ISRDrone :> MissionDrone {
        attribute :>> mtow = 220.0;             // kg
        attribute :>> wingspan = 7.2;           // m
        attribute :>> maxEndurance = 7.0;       // hr
        attribute ceiling : Real = 6100.0;      // m (~20,000 ft)
        attribute cruiseSpeed : Real = 130.0;   // km/h

        /* Redefine payload to ISR-specific payload bay */
        redefines payloadBay : ISRPayloadBay;

        /* Redefine data link to wideband CDL system */
        redefines dataLinkSystem : WidebandCDLSystem;
    }

    /* ══════════════════════════════════════════════════════════════
     *  GROUND CONTROL STATION (external reference)
     * ══════════════════════════════════════════════════════════════ */

    part def GroundControlStation {
        attribute operatorConsoles : Integer = 2;

        port commandOut : CommandPort[1];
        port telemetryIn : TelemetryPort[1];
        port videoDisplayIn : VideoSinkPort[1];
    }

    /* ══════════════════════════════════════════════════════════════
     *  AIRFRAME
     * ══════════════════════════════════════════════════════════════ */

    part def Airframe {
        attribute material : String = "carbon-fiber composite";
        attribute structuralLoadMargin : Real = 1.5;
        attribute wettedArea : Real = 6.8;             // m^2

        part fuselage : Fuselage[1];
        part wings : Wing[2];                          // left and right
        part tailAssembly : TailAssembly[1];
        part landingGear : LandingGear[1];
    }

    part def Fuselage {
        attribute length : Real = 3.6;                 // m
        attribute maxDiameter : Real = 0.45;           // m
    }

    part def Wing {
        attribute span : Real = 3.6;                   // m (half-span)
        attribute chord : Real = 0.4;                  // m
    }

    part def TailAssembly {
        attribute configuration : String = "V-tail";
        part ruddervator : Ruddervator[2];             // V-tail pair
    }

    part def Ruddervator {
        attribute deflectionRange : Real = 30.0;       // degrees ±
    }

    part def LandingGear {
        attribute gearType : String = "fixed tricycle";
    }

    /* ══════════════════════════════════════════════════════════════
     *  PROPULSION SYSTEM (battery-electric)
     * ══════════════════════════════════════════════════════════════ */

    part def PropulsionSystem {
        doc /* Battery-electric pusher propulsion. Motor controller
               draws from the main power bus via PowerConsumePort. */

        part motor : ElectricMotor[1];
        part motorController : MotorController[1];
        part propeller : Propeller[1];

        port powerIn : PowerConsumePort[1];
        port thrustPort : ThrustPort[1];
    }

    part def ElectricMotor {
        attribute ratedPower : Real = 8000.0;          // W
        attribute peakPower : Real = 12000.0;          // W
        attribute efficiency : Real = 0.94;
        attribute weight : Real = 4.2;                 // kg
        attribute motorType : String = "brushless outrunner";
    }

    part def MotorController {
        attribute maxCurrent : Real = 120.0;           // A
        attribute inputVoltage : Real = 50.0;          // V nominal
    }

    part def Propeller {
        attribute bladeCount : Integer = 3;
        attribute diameter : Real = 0.76;              // m
        attribute material : String = "carbon-fiber";
    }

    /* ══════════════════════════════════════════════════════════════
     *  AVIONICS SYSTEM
     * ══════════════════════════════════════════════════════════════ */

    part def AvionicsSystem {
        part flightMgmtComputer : FlightManagementComputer[1];
        part inertialNavUnit : InertialNavigationUnit[1];
        part gpsReceiver : GPSReceiver[1];
        part altimeters : Altimeter[2];                // dual-redundant
        part missionProcessors : MissionProcessor[1..*]; // at least one

        port navDataOut : NavDataPort[1];
        port controlBusPort : ControlBusPort[1];
        port powerIn : PowerConsumePort[1];
        port commandIn : CommandPort[1];
    }

    part def FlightManagementComputer {
        attribute processorType : String = "ARM Cortex-R52";
        attribute memory : Real = 2048.0;              // MB
        port controlBusPort : ControlBusPort[1];
    }

    part def InertialNavigationUnit {
        attribute navType : String = "MEMS IMU";
        attribute driftRate : Real = 0.5;              // deg/hr
    }

    part def GPSReceiver {
        attribute channels : Integer = 72;
        attribute gpsType : String = "dual-frequency L1/L5 M-code";
        attribute accuracy : Real = 0.5;               // m CEP
    }

    /* Altimeter: accuracy left unbound so specializations can bind it
       without "cannot override a binding feature value" errors. */
    part def Altimeter {
        attribute altimeterType : String = "radar + barometric";
        attribute maxAltitude : Real = 9000.0;         // m
        attribute accuracy : Real;                     // m — set per usage
    }

    part def MissionProcessor {
        attribute processorType : String = "NVIDIA Jetson Orin NX";
        attribute power : Real = 25.0;                 // W
    }

    /* ══════════════════════════════════════════════════════════════
     *  POWER SYSTEM (battery-electric — detail in 04)
     * ══════════════════════════════════════════════════════════════ */

    part def PowerSystem {
        attribute nominalVoltage : Real = 50.0;        // V
        attribute peakLoad : Real = 10000.0;           // W

        part primaryBattery : BatteryPack[1];
        part reserveBattery : BatteryPack[1];          // emergency reserve
        part pdu : PowerDistributionUnit[1];
    }

    part def BatteryPack {
        attribute chemistry : String;                  // set per usage
        attribute capacity : Real;                     // Wh — set per usage
        attribute weight : Real;                       // kg — set per usage
        attribute nominalVoltage : Real = 50.0;        // V

        port dischargePort : PowerSupplyPort[1];
        port chargePort : PowerConsumePort[1];
    }

    part def PowerDistributionUnit {
        attribute busCount : Integer = 3;              // essential, mission, utility

        port mainSupplyIn : PowerConsumePort[1];
        port avionicsSupplyPort : PowerSupplyPort[1];
        port payloadSupplyPort : PowerSupplyPort[1];
        port dataLinkSupplyPort : PowerSupplyPort[1];
        port propulsionSupplyPort : PowerSupplyPort[1];
    }

    /* ══════════════════════════════════════════════════════════════
     *  PAYLOAD BAY (base; ISR variant uses redefine)
     * ══════════════════════════════════════════════════════════════ */

    part def PayloadBay {
        attribute maxPayloadMass : Real = 35.0;        // kg

        port videoOut : VideoSourcePort[1];
        port powerIn : PowerConsumePort[1];
    }

    part def ISRPayloadBay :> PayloadBay {
        part eoIrTurret : EO_IR_Turret[1];
        part sarRadar : SARRadar[0..1];                // optional SAR
        part sigintReceiver : SIGINT_Receiver[0..1];   // optional SIGINT

        port radarDataOut : RadarDataPort[0..1];
    }

    // Forward declarations (detail in 05_payload.sysml)
    part def EO_IR_Turret;
    part def SARRadar;
    part def SIGINT_Receiver;

    /* ══════════════════════════════════════════════════════════════
     *  DATA LINK SYSTEM
     * ══════════════════════════════════════════════════════════════ */

    part def DataLinkSystem {
        part cdlModem : CDL_Modem[1];
        part satcomTerminal : SATCOM_Terminal[1];
        part iffTransponder : IFF_Transponder[1];
        part antennas : Antenna[2];                    // primary + backup

        port rfPort : RF_Port[1];
        port videoIn : VideoSinkPort[1];
        port telemetryIn : NavDataPort[1];
        port commandOut : CommandPort[1];
        port powerIn : PowerConsumePort[1];
    }

    /* WidebandCDLSystem: ISR variant with subsets demo */
    part def WidebandCDLSystem :> DataLinkSystem {
        attribute bandwidth : Real = 137.0;            // Mbps
        attribute encryptionStandard : String = "Type-1 NSA";

        // subsets: wideband antennas are a subset of all antennas
        part widebandAntennas subsets antennas : WidebandAntenna[2];
    }

    part def CDL_Modem {
        attribute maxDataRate : Real = 137.0;          // Mbps
        attribute frequency : String = "Ku-band";
    }

    part def SATCOM_Terminal {
        attribute band : String = "Ku-band";
        attribute dataRate : Real = 20.0;              // Mbps
    }

    part def IFF_Transponder {
        attribute modes : String = "Mode 5, Mode S";
    }

    /* Antenna base: gain left unbound so specializations can bind it */
    part def Antenna {
        attribute gain : Real;                         // dBi — set in specializations
        attribute polarization : String = "dual-circular";
    }

    part def WidebandAntenna :> Antenna {
        attribute :>> gain = 38.0;                     // dBi
        attribute beamwidth : Real = 3.5;              // degrees
    }
}
