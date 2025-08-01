all: volume_controller

volume_controller: volume_controller.swift
	swiftc volume_controller.swift -o volume_controller

clean:
	rm -f volume_controller

.PHONY: all clean