within ;
package CartPole
  // Cart on a rail with an inverted pendulum. Angle zero is upright.
  // Parameters match the classic cart-pole: 1 kg cart, 0.1 kg pole, 0.5 m half-length.
  model Plant
    parameter Real cartMass = 1.0;
    parameter Real poleMass = 0.1;
    parameter Real halfLength = 0.5;
    parameter Real gravity = 9.8;
    parameter Real initialAngle = 0.20943951023931956;
    Real x(start = 0, fixed = true);
    Real x_dot(start = 0, fixed = true);
    Real theta(start = initialAngle, fixed = true);
    Real theta_dot(start = 0, fixed = true);
    input Real force;
  protected
    Real totalMass;
    Real poleMassLength;
    Real costheta;
    Real sintheta;
    Real temp;
    Real thetaAcc;
    Real xAcc;
  equation
    totalMass = cartMass + poleMass;
    poleMassLength = poleMass * halfLength;
    costheta = cos(theta);
    sintheta = sin(theta);
    temp = (force + poleMassLength * theta_dot * theta_dot * sintheta) / totalMass;
    thetaAcc = (gravity * sintheta - costheta * temp) / (halfLength * (4.0 / 3.0 - poleMass * costheta * costheta / totalMass));
    xAcc = temp - poleMassLength * thetaAcc * costheta / totalMass;
    der(x) = x_dot;
    der(x_dot) = xAcc;
    der(theta) = theta_dot;
    der(theta_dot) = thetaAcc;
  end Plant;

  model Drive
    input Real command;
    output Real force;
  equation
    force = command;
  end Drive;
end CartPole;
