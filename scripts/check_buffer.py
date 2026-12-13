"""Check the buffer transfer curve against numeric pass criteria."""
import sys
import numpy as np

VDD = 1.2

# ngspice wrdata writes two columns: input voltage, output voltage
vin, vout = np.loadtxt(sys.argv[1], unpack=True)

v_low = vout[0]                          # input 0 V   -> output should be ~0 V
v_high = vout[-1]                        # input VDD   -> output should be ~VDD
vm = np.interp(VDD / 2, vout, vin)       # input where output crosses VDD/2
gain = np.max(np.abs(np.gradient(vout, vin)))  # steepest slope of the curve

checks = {
    "output follows input": v_high > v_low,
    "low level < 5% of VDD": v_low < 0.05 * VDD,
    "high level > 95% of VDD": v_high > 0.95 * VDD,
    "VM between 35% and 65% of VDD": 0.35 * VDD < vm < 0.65 * VDD,
    "peak gain > 10": gain > 10,
}

print(f"VOL={v_low:.3f} V  VOH={v_high:.3f} V  VM={vm:.3f} V  gain={gain:.1f}")
for name, ok in checks.items():
    print(f"[{'PASS' if ok else 'FAIL'}] {name}")

# Exit code 0 = success, 1 = failure. This is what CI looks at.
sys.exit(0 if all(checks.values()) else 1)
