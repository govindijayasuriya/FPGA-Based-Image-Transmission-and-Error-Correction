
import serial
import argparse
from PIL import Image

IMAGE_SIZE = 64
BAUD_RATE = 115200

def receive_image(port):
    print(f"Connecting to {port}...")

    with serial.Serial(port, BAUD_RATE, timeout=5) as ser:
        print("Waiting for FPGA image...")

        # Find frame header AA 55
        previous = None

        while True:
            current = ser.read(1)

            if not current:
                continue

            if previous == 0xAA and current[0] == 0x55:
                break

            previous = current[0]

        print("Image header detected. Receiving pixels...")

        data = ser.read(IMAGE_SIZE)

        if len(data) != IMAGE_SIZE:
            raise RuntimeError(
                f"Incomplete image: received {len(data)} of 64 bytes"
            )

        image = Image.frombytes("L", (8, 8), data)
        image = image.resize((400, 400), Image.Resampling.NEAREST)

        image.save("received_image.png")
        image.show()

        print("Image received successfully!")
        print("Saved as received_image.png")

if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("port", help="Serial COM port, e.g. COM5")
    args = parser.parse_args()

    receive_image(args.port)
