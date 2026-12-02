# MOTOR PI + PWM CONTROLLER
Motor speed control for EV using PI Controller + PWM inverter
## 1. What is this project?
This project controls the speed of a DC Motor in an Electric Vehicle
We give a target speed. The PI Controller checks the real speed, finds the error, and changes the PWM duty to make the motor follow the target speed
**Goal:** If target speed changes, motor speed must also change an follow it
No need to draw simulink by hand. `PWM.m` will buil the model an run it
**Model:** `motor_pi_pwm_sim.slx`
**Time:** 0 to 2.5 sec
## 2. Files
|Files|Work|
|:--|:--|
|`PWM.m`|Main file. Builds and runs the model |
|`motor_pi_pwm_sim.slx`|Simulink model (made by PWM.m)|
|`WAVES_MATLAB.jpg`|Shows the output waveforms|
|`Readme.md`|This file|
## 3. Block diagram
`Sim_Clock`-->`Control_Stimulus`-->`PI_Controller`-->`EV_Motor_Plant`-->`Control_Scope`
|Block|Work|
|:---|:---|
|`Sim_Clock`|Gives Time|
|`Control_Stimulus`|Gives test inpts - `ref_speed`(target)+`max_duty`|
|`PI_Controller`|Brain. Finds error and gives `duty_cycle`+`motor_enable`|
|`EV_Motor_Plant`|Real Motor. Input=Duty, Output=Speed|
|`Speed_Mux`|Joines `ref_speed`+`actual_speed` for Plot 1|
|`Duty_MUX`|Joins `duty_cycle~+`motor_enable` for Plot 2|
|`Control Scope`|Shows 3 graphs|
## 4. How PI Works
`error``=ref_speed`-`actual_speed`
`duty`=`Kp_error`+`Ki_integral`(integral)
- **P(Proportional):** If error is big, duty is big. Fast response
- **I(Imtegral):** If small error stays for a long time, it adds uo and makes error zero
- **PWM:** duty from 0 to 100% controls motor voltage
- High duty=High voltage=High speed
- Low duty=Low voltage=Low speed
- **Closed Loop:** Output is checked again with input. So error is corrected again and again
## 5. Code
- The code is available in the `PWM.m` file
## 6. Waveform results
- Scope has three plots. X-Axis is time (0 to 2.5 seconds)
- Plot 1: Speed tracking - Target vs Real Speed
- Yellow line=`ref_spee`d(Target)
- 0 to 1.0 seconds: ~170(flat)
- 1.0 to 1.6 seconds: Drops to ~50(target decreased)
- After 1.6 seconds: Rises to ~130
- Blue line=`actual_speed`(Real speed)
- 0.1 seconds to 0.7 seconds: Rises smoothly to ~150, no overshoot
- At 1.0 seconds: Drops to ~100, follows target
- At 1.6 seconds: Rises to ~15o, then drops to ~50 at 2.1 seconds
**Meaning:** Motor follows target correctly, PI Controller is working
- Plot 2: PWM Duty + `motor_enable`
- Yellow Line=`motor_enable`/`max_duty`:
- Upto 1 seconds: ~230
- 1.0 to 1.6 seconds: ~100
- After 1.6 seconds: ~230 again
- Blue Line=`duty_cycle` (PI Output)
- Start: Rises to ~150
- At 1.0 seconds: Drops to ~100
- At 1.6 seconds: Rises to ~200
- At 2.1 seconds: Drops to ~0 (Motor OFF)
  **Meaning:** Duty changes with error, if speed is low, duty goes up. If speed is high. duty goes down
- Plot 3: Motor speed in RPM
- 
|Time|Speed|What Happened?|
|:----|:---|:----|
|0 to 0.1s|0 RPM|Starting delay|
|0.1 to 0.8s|0-->~3500 RPM|Smooth start|
|0.8 to 1.3s|3500--->~4700 RPM|Targt increased|
|1.3s to 1.6 s|~4700 RPM|flat|
|1.6 to 2.1 s|4700-->~1200 RPM|Target decreased/Braking|
|After 2.1 s|0 RPM|Motor OFF|
**Meaning:** Rise time is ~0.7 s, no big overshoot, steady state is stable
## 7. Result
- Speed tracking works - real speed follows target speed
- PI Works - steady error is almost zero
- PWM works - duty changes with error, not fixed
- Stability works - no shaking, no overshoot
- Safety works - at 2.1 s, motor turns OFF
## 8. How to run
1. Open MATLAB R2026a
2. Download PWM.m file and run
3. The model will build and scope will open
  
  
