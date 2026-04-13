/**
 * ═══════════════════════════════════════════════════════════════════
 *  04_power_and_thermal.sysml — Battery Power & Thermal Model
 * ═══════════════════════════════════════════════════════════════════
 *
 *  Battery-electric power budget, operating modes, and thermal
 *  management. No ICE/generator components.
 * ═══════════════════════════════════════════════════════════════════
 */

package ISRDronePower {

    public import ScalarValues::*;
    public import SI::*;
    public import ISRDroneInterfaces::*;

    /* ══════════════════════════════════════════════════════════════
     *  POWER BUDGET
     * ══════════════════════════════════════════════════════════════ */

    attribute def PowerBudget {
        attribute propulsionPower : Real;       // W
        attribute avionicsPower : Real;         // W
        attribute payloadPower : Real;          // W
        attribute dataLinkPower : Real;         // W
        attribute thermalPower : Real;          // W
        attribute totalPower : Real;            // W
    }

    /* ══════════════════════════════════════════════════════════════
     *  OPERATING MODES
     * ══════════════════════════════════════════════════════════════ */

    part def NominalPowerMode {
        doc /* Standard loiter — EO/IR active, CDL at half-rate. */
        attribute budget : PowerBudget {
            attribute :>> propulsionPower = 3500.0;
            attribute :>> avionicsPower = 250.0;
            attribute :>> payloadPower = 350.0;
            attribute :>> dataLinkPower = 200.0;
            attribute :>> thermalPower = 100.0;
            attribute :>> totalPower = 4400.0;
        }
    }

    part def PeakPowerMode {
        doc /* All sensors active, full-rate CDL + SATCOM. */
        attribute budget : PowerBudget {
            attribute :>> propulsionPower = 5000.0;
            attribute :>> avionicsPower = 400.0;
            attribute :>> payloadPower = 900.0;
            attribute :>> dataLinkPower = 400.0;
            attribute :>> thermalPower = 200.0;
            attribute :>> totalPower = 6900.0;
        }
    }

    part def EmergencyPowerMode {
        doc /* Reserve battery only. Payload shed, minimum nav
               and emergency data link. Target: 30 min flight. */
        attribute budget : PowerBudget {
            attribute :>> propulsionPower = 2500.0;
            attribute :>> avionicsPower = 200.0;
            attribute :>> payloadPower = 0.0;
            attribute :>> dataLinkPower = 100.0;
            attribute :>> thermalPower = 0.0;
            attribute :>> totalPower = 2800.0;
        }
    }

    /* ══════════════════════════════════════════════════════════════
     *  BATTERY DETAIL
     * ══════════════════════════════════════════════════════════════ */

    part def PrimaryBatteryDetail {
        doc /* Main flight battery — sized for 7 hr endurance
               at nominal 4.4 kW draw (~31 kWh usable). */

        attribute cellChemistry : String = "NMC 21700";
        attribute nominalVoltage : Real = 50.0;        // V (12S)
        attribute capacity : Real = 32000.0;           // Wh
        attribute weight : Real = 110.0;               // kg
        attribute cycleLife : Integer = 800;

        part cells : BatteryCell[12];                  // 12S configuration
        part bms : BatteryManagementSystem[1];
    }

    part def ReserveBatteryDetail {
        doc /* Emergency reserve — 30 min at 2.8 kW (1,400 Wh). */

        attribute cellChemistry : String = "LiFePO4";
        attribute nominalVoltage : Real = 50.0;        // V
        attribute capacity : Real = 1500.0;            // Wh
        attribute weight : Real = 10.0;                // kg
        attribute cycleLife : Integer = 2000;

        part cells : BatteryCell[16];                  // 16S LFP
        part bms : BatteryManagementSystem[1];
    }

    part def BatteryCell {
        attribute cellVoltage : Real;                  // V — varies by chemistry
        attribute cellCapacity : Real;                 // Ah
    }

    part def BatteryManagementSystem {
        attribute cellBalancing : Boolean = true;
        attribute overTempProtection : Boolean = true;
        attribute stateOfChargeAccuracy : Real = 2.0;  // %
    }

    /* ══════════════════════════════════════════════════════════════
     *  THERMAL MANAGEMENT
     * ══════════════════════════════════════════════════════════════ */

    part def ThermalManagementSystem {
        doc /* Passive + ram-air cooling for battery and avionics. */

        attribute maxDissipation : Real = 1200.0;      // W

        part ramAirInlet : RamAirInlet[1];
        part heatSinks : HeatSink[2];                 // battery + avionics

        port powerIn : PowerConsumePort[1];
    }

    part def RamAirInlet {
        attribute inletArea : Real = 0.005;            // m^2
    }

    part def HeatSink {
        attribute material : String = "aluminum 6061";
        attribute thermalResistance : Real;            // K/W — set per usage
    }
}
