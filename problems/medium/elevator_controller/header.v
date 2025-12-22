// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module elevator_controller (
    input clk, reset,
    input up_request, down_request,
    output [1:0] state
);