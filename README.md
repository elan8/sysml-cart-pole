# Cart-pole (SysML v2)

> **Archived.** This was an early version of the cart-pole example, with a Cadlo closed loop only. The
> maintained example, with Run42 verification against the Modelica plant and a Doc42 report, is the
> `examples/cart-pole` folder of [Run42](https://github.com/elan8/run42-release), from its next release. This
> repository is no longer updated.

A cart on a rail with an inverted pendulum. The pole is unstable: leave it alone and it falls. A sampled controller reads cart position, cart speed, pole angle and pole rate, and pushes the cart so the pole stays upright.

This repository is a worked example of [Run42](https://github.com/elan8/run42-release) and [Cadlo](https://github.com/cadlo-lang/cadlo) on one SysML v2 model. The model states the requirements. The plant equations live in Modelica. The balance controller is Cadlo. Verification asks whether a lean recovers without leaving the rail or exceeding the force limit.

```text
SysML v2 requirements + plant
        ->  Cadlo balance controller
        ->  closed-loop run
        ->  verdict per requirement
```

## The rig

The plant uses the classic cart-pole parameters:

| Quantity | Value |
| --- | --- |
| Cart mass | 1.0 kg |
| Pole mass | 0.1 kg |
| Pole half-length | 0.5 m |
| Gravity | 9.8 m/s² |
| Rail | ±2.4 m from centre |
| Drive force | ±10 N |
| Sample period | 20 ms |

Angle zero is upright. The reference run starts at rest with the pole leaned 12°.

## What is verified

| ID | Requirement | Case |
| --- | --- | --- |
| CP-001 | From a 12° lean at rest, the pole is within 2° of upright after 5 s. | `recoverTest` |
| CP-002 | During that run the pole never goes past 15° from upright. | `uprightTest` |
| CP-003 | The cart stays within 2.4 m of the rail centre. | `railTest` |
| CP-004 | The commanded force stays within ±10 N. | `forceTest` |

A fifth case runs the same plant with no controller. It must **fail** CP-001: the pole falls. A check that cannot fail proves nothing.

The Cadlo controller is linear state feedback, saturated at ±10 N:

```text
F = clamp(k_x x + k_v v + k_θ θ + k_ω ω, -10 N, 10 N)
```

The gains come from a discrete LQR design on the plant linearized at the upright equilibrium.

## Run the Cadlo loop

You need [Cadlo 0.4.2](https://github.com/cadlo-lang/cadlo/releases/tag/v0.4.2) or later.

```sh
cadlo check control/Balance.cadlo --controller
cadlo test control/closed_loop.cadlo
cadlo run control/closed_loop.cadlo
```

The closed-loop test recovers from 12°, stays on the rail, and keeps the force inside ±10 N. Set every gain in `control/Balance.cadlo` to zero and run the test again: it fails, because the pole falls.

`cadlo run` prints the sampled cart position, pole angle and force.

## Model

| File | Contents |
| --- | --- |
| [`model/CartPole.sysml`](model/CartPole.sysml) | Requirements, rig structure, verification cases |
| [`model/CartPole.mo`](model/CartPole.mo) | Cart-pole equations |
| [`control/Balance.cadlo`](control/Balance.cadlo) | Balance controller |
| [`control/closed_loop.cadlo`](control/closed_loop.cadlo) | Cadlo plant, closed-loop test, and a no-control case |
| [`control/Trace.cadlo`](control/Trace.cadlo) | CSV printer for `cadlo run` |

Check the SysML model with Spec42:

```sh
spec42 check model --disable-kpar-library domain --disable-kpar-library method --warnings-as-errors
```

## Status

The Cadlo closed loop runs today. Run42 verification of the Cadlo controller against the Modelica plant is the next step, once the Run42 Cadlo host is the path used for this example. The SysML cases already name the requirements those runs must judge.

## Limits

This is a simulation of a first-estimate model. The verdicts hold for these parameters only. They are not test results of a built rig.

## License

MIT. See [LICENSE](LICENSE).
