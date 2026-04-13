/**
 * ═══════════════════════════════════════════════════════════════════
 *  05_payload.sysml — ISR Payload Definitions & Variants
 * ═══════════════════════════════════════════════════════════════════
 *
 *  EO/IR turret, SAR radar, and SIGINT receiver sized for a
 *  Group 3 battery-electric UAS. Demonstrates SysML v2 variation
 *  points for payload configuration management.
 * ═══════════════════════════════════════════════════════════════════
 */

package ISRDronePayload {

    public import ScalarValues::*;
    public import SI::*;
    public import ISRDroneInterfaces::*;

    /* ══════════════════════════════════════════════════════════════
     *  EO/IR TURRET — Primary ISR Sensor
     * ══════════════════════════════════════════════════════════════ */

    part def EO_IR_Turret {
        doc /* Compact multi-spectral EO/IR turret. Stabilized
               gimbal with continuous 360° azimuth coverage. */

        attribute weight : Real = 8.5;                 // kg
        attribute power : Real = 120.0;                // W
        attribute stabilization : String = "3-axis gyro-stabilized";

        part electroOpticalCamera : ElectroOpticalCamera[1];
        part infraredCamera : InfraredCamera[1];
        part laserRangefinder : LaserRangefinder[1];
        part gimbalAssembly : GimbalAssembly[1];
        part imageProcessor : ImageProcessor[1];

        port videoOut : VideoSourcePort[1];
        port powerIn : PowerConsumePort[1];
    }

    part def ElectroOpticalCamera {
        attribute sensorType : String = "CMOS 4K";
        attribute resolution : String = "3840x2160";
        attribute focalLength : String = "15-300mm continuous zoom";
        attribute spectralBand : String = "400-900 nm visible/near-IR";
    }

    part def InfraredCamera {
        attribute sensorType : String = "uncooled VOx LWIR";
        attribute resolution : String = "640x512";
        attribute spectralBand : String = "7.5-13.5 µm LWIR";
        attribute netd : Real = 0.04;                  // K
    }

    part def LaserRangefinder {
        attribute wavelength : Real = 1550.0;          // nm (eye-safe)
        attribute maxRange : Real = 10000.0;           // m
        attribute accuracy : Real = 3.0;               // m ±
    }

    part def GimbalAssembly {
        attribute azimuthRange : String = "continuous 360°";
        attribute elevationRange : String = "-120° to +30°";
        attribute slewRate : Real = 90.0;              // degrees/sec
    }

    part def ImageProcessor {
        doc /* Embedded GPU for real-time target detection and
               tracking. Runs ATR and geo-registration. */

        attribute processorType : String = "NVIDIA Jetson Orin NX";
        attribute power : Real = 25.0;                 // W
    }

    /* ══════════════════════════════════════════════════════════════
     *  SAR RADAR — Optional Synthetic Aperture Radar
     * ══════════════════════════════════════════════════════════════ */

    part def SARRadar {
        doc /* Compact SAR for all-weather, day/night ground imaging.
               Strip-map and spotlight modes. */

        attribute weight : Real = 12.0;                // kg
        attribute power : Real = 250.0;                // W
        attribute frequency : String = "Ku-band";

        attribute stripMapRes : Real = 1.0;            // m
        attribute spotlightRes : Real = 0.3;           // m

        port radarDataOut : RadarDataPort[1];
        port powerIn : PowerConsumePort[1];
    }

    /* ══════════════════════════════════════════════════════════════
     *  SIGINT RECEIVER — Optional Signals Intelligence
     * ══════════════════════════════════════════════════════════════ */

    part def SIGINT_Receiver {
        doc /* Wideband signals intelligence receiver for ESM
               and COMINT. Covers 20 MHz to 6 GHz. */

        attribute weight : Real = 4.0;                 // kg
        attribute power : Real = 80.0;                 // W
        attribute frequencyCoverage : String = "20 MHz - 6 GHz";

        part dfAntennas : DirectionFindingAntenna[4];  // 4-element DF array

        port powerIn : PowerConsumePort[1];
    }

    part def DirectionFindingAntenna {
        attribute dfMethod : String = "interferometric";
        attribute accuracy : Real = 3.0;               // degrees RMS
    }

    /* ══════════════════════════════════════════════════════════════
     *  VARIATION POINTS — Payload Configuration Variants
     * ══════════════════════════════════════════════════════════════ */

    variation part def PayloadConfig {
        doc /* Payload configuration variation point. Selectable
               at mission planning time based on collection needs. */

        variant part StandardEOIR {
            doc /* EO/IR only — lightweight, maximum endurance. */
            attribute totalWeight : Real = 8.5;        // kg
            attribute totalPower : Real = 120.0;       // W

            part eoIrTurret : EO_IR_Turret[1];
        }

        variant part EnhancedEOIR_SAR {
            doc /* EO/IR + SAR — all-weather multi-INT. */
            attribute totalWeight : Real = 20.5;       // kg
            attribute totalPower : Real = 370.0;       // W

            part eoIrTurret : EO_IR_Turret[1];
            part sarRadar : SARRadar[1];
        }

        variant part FullMultiINT {
            doc /* EO/IR + SAR + SIGINT — maximum collection. */
            attribute totalWeight : Real = 24.5;       // kg
            attribute totalPower : Real = 450.0;       // W

            part eoIrTurret : EO_IR_Turret[1];
            part sarRadar : SARRadar[1];
            part sigintReceiver : SIGINT_Receiver[1];
        }

        variant part SIGINT_Only {
            doc /* SIGINT standalone — signals collection focus. */
            attribute totalWeight : Real = 4.0;        // kg
            attribute totalPower : Real = 80.0;        // W

            part sigintReceiver : SIGINT_Receiver[1];
        }
    }
}
