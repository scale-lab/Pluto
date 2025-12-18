#!/bin/bash
# This script calls iverilog inside the Singularity container
singularity exec  sing.sif iverilog "$@"