/*
 * SPDX-FileCopyrightText: 2026 Elan8
 * SPDX-License-Identifier: MIT
 *
 * A cart on a rail with an inverted pendulum. The plant equations are in
 * CartPole.mo. The balance controller is Cadlo (control/Balance.cadlo).
 * Angle zero is upright. The reference run starts at rest with a 12 degree lean.
 */
package PhysicalModeling {
    private import ScalarValues::*;
    metadata def ModelicaModel {
        attribute className : String;
        attribute resourceUri : String;
    }
}

package CartPole {
    private import ScalarValues::*;
    private import ISQ::*;
    private import SI::*;
    private import PhysicalModeling::*;

    enum def VerificationMethodKind { test; }
    metadata def VerificationMethod { attribute kind : VerificationMethodKind; }

    part def Plant {
        doc /* Cart-pole plant. Angle zero is upright. */
        @ModelicaModel { className = "CartPole.Plant"; resourceUri = "CartPole.mo"; }
        attribute cartMass : MassValue default = 1.0 [kg];
        attribute poleMass : MassValue default = 0.1 [kg];
        attribute halfLength : LengthValue default = 0.5 [m];
        attribute gravity : AccelerationValue default = 9.8 [m / s**2];
        attribute initialAngle : AngularMeasureValue default = 0.20943951023931956 [rad];
        attribute x : LengthValue;
        attribute x_dot : SpeedValue;
        attribute theta : AngularMeasureValue;
        attribute theta_dot : AngularVelocityValue;
        attribute force : ForceValue;
    }

    part def Drive {
        @ModelicaModel { className = "CartPole.Drive"; resourceUri = "CartPole.mo"; }
        attribute command : ForceValue;
        attribute force : ForceValue;
    }

    part def Controller {
        doc /* Sampled balance controller, implemented in Cadlo. */
        attribute samplePeriod : DurationValue = 0.02 [s];
        attribute forceLimit : ForceValue = 10 [N];
        attribute x : LengthValue;
        attribute x_dot : SpeedValue;
        attribute theta : AngularMeasureValue;
        attribute theta_dot : AngularVelocityValue;
        attribute force : ForceValue;
    }

    part def Rig {
        part plant : Plant;
        part drive : Drive;
        part controller : Controller;
        attribute railLimit : LengthValue = 2.4 [m];
        bind controller.x = plant.x;
        bind controller.x_dot = plant.x_dot;
        bind controller.theta = plant.theta;
        bind controller.theta_dot = plant.theta_dot;
        bind drive.command = controller.force;
        bind plant.force = drive.force;
    }

    part def OpenLoopRig {
        doc /* Same plant, no balance force. The pole falls. */
        part plant : Plant;
        attribute force : ForceValue = 0 [N];
        bind plant.force = force;
    }

    requirement <'CP-001'> recoverFromLean {
        doc /* From a 12 degree lean at rest, the pole is within 2 degrees of upright after 5 s. */
    }
    requirement <'CP-002'> stayNearUpright {
        doc /* During recovery from a 12 degree lean, the pole never goes past 15 degrees from upright. */
    }
    requirement <'CP-003'> stayOnRail {
        doc /* During recovery, the cart stays within 2.4 m of the rail centre. */
    }
    requirement <'CP-004'> respectForceLimit {
        doc /* The commanded force stays within 10 N in either direction. */
    }

    verification recoverTest {
        @VerificationMethod { kind = VerificationMethodKind::test; }
        subject rig : Rig;
        objective { verify recoverFromLean; }
        action stimulus { accept after 5 [s]; }
        assert constraint upright {
            rig.plant.theta <= 0.03490658503988659 [rad] and
            rig.plant.theta >= -0.03490658503988659 [rad]
        }
    }

    verification uprightTest {
        @VerificationMethod { kind = VerificationMethodKind::test; }
        subject rig : Rig;
        objective { verify stayNearUpright; }
        action stimulus { accept after 5 [s]; }
        assert constraint withinLean {
            rig.plant.theta <= 0.2617993877991494 [rad] and
            rig.plant.theta >= -0.2617993877991494 [rad]
        }
    }

    verification railTest {
        @VerificationMethod { kind = VerificationMethodKind::test; }
        subject rig : Rig;
        objective { verify stayOnRail; }
        action stimulus { accept after 5 [s]; }
        assert constraint onRail {
            rig.plant.x <= rig.railLimit and
            rig.plant.x >= -rig.railLimit
        }
    }

    verification forceTest {
        @VerificationMethod { kind = VerificationMethodKind::test; }
        subject rig : Rig;
        objective { verify respectForceLimit; }
        action stimulus { accept after 5 [s]; }
        assert constraint withinForce {
            rig.controller.force <= rig.controller.forceLimit and
            rig.controller.force >= -rig.controller.forceLimit
        }
    }

    package Alternatives {
        private import CartPole::*;
        private import SI::*;

        requirement <'CP-A1'> openLoopRecovers {
            doc /* With no controller, the pole still has to recover from a 12 degree lean. This case must fail. */
        }

        verification openLoopTest {
            @VerificationMethod { kind = VerificationMethodKind::test; }
            subject rig : OpenLoopRig;
            objective { verify openLoopRecovers; }
            action stimulus { accept after 5 [s]; }
            assert constraint upright {
                rig.plant.theta <= 0.03490658503988659 [rad] and
                rig.plant.theta >= -0.03490658503988659 [rad]
            }
        }
    }
}
