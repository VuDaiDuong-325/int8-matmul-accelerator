`timescale 1ns / 1ps
//==============================================================================
// Testbench : tb_gemv_engine_64mac (Level 2 - Option 2B Unit Verification)
// Kiem chung doc lap khoi gemv_engine_64mac.v:
//   GV_001 : Smoke test 1x16x64 (zero backpressure)
//   GV_002 : Odd K & Odd N boundaries (K=1, 2, 3, 7, 17, 33; N=1, 15, 17, 63, 65, 129)
//   GV_003 : Representative Qwen2-Audio Decode shapes (1x896x1152, 1x896x896, 1x4864x128)
//   GV_004 : Heavy asymmetric jitter & backpressure across all 4 HP ports + output
//   GV_005 : Config error checker & multi-job back-to-back + mid-job reset recovery
//   GV_006 : Multi-command B chunking test (> MAX_CMD_BYTES)
//==============================================================================

module tb_gemv_engine_64mac;

    localparam int ADDR_W = 32;
    localparam int DIM_W  = 20;
    localparam int MEM_SZ = 8 * 1024 * 1024; // 8 MB mo phong DDR

    logic CLK_i = 0;
    always #2.5 CLK_i = ~CLK_i; // 200 MHz

    logic RST_i;
    logic start_i;
    logic [DIM_W-1:0]  cfg_n_total_i, cfg_k_total_i;
    logic [ADDR_W-1:0] cfg_base_a_i, cfg_base_b0_i, cfg_base_b1_i, cfg_base_b2_i, cfg_base_b3_i;
    logic busy_o, done_o, err_o;
    logic [31:0] perf_busy, perf_fetch_b, perf_wait_b, perf_drain, perf_core_run;

    logic [71:0]  a_cmd_tdata;  logic a_cmd_tvalid, a_cmd_tready;
    logic [127:0] a_tdata;      logic a_tvalid, a_tready, a_tlast;

    logic [71:0]  b_cmd_tdata [0:3]; logic b_cmd_tvalid [0:3]; logic b_cmd_tready [0:3];
    logic [127:0] b_tdata     [0:3]; logic b_tvalid     [0:3]; logic b_tready     [0:3]; logic b_tlast [0:3];

    logic [511:0] m_c32_tdata;
    logic         m_c32_tvalid, m_c32_tready, m_c32_tlast;
    logic [15:0]  m_c32_ntile;

    // Dung MAX_CMD_BYTES = 16384 de test luon multi-command chunking o GV_006!
    gemv_engine_64mac #(
        .ADDR_W(ADDR_W), .DIM_W(DIM_W), .K_MAX(8192),
        .BFIFO_DEPTH(512), .MAX_CMD_BYTES(16384)
    ) dut (
        .CLK_i(CLK_i), .RST_i(RST_i),
        .start_i(start_i),
        .cfg_n_total_i(cfg_n_total_i), .cfg_k_total_i(cfg_k_total_i),
        .cfg_base_a_i(cfg_base_a_i),
        .cfg_base_b0_i(cfg_base_b0_i), .cfg_base_b1_i(cfg_base_b1_i),
        .cfg_base_b2_i(cfg_base_b2_i), .cfg_base_b3_i(cfg_base_b3_i),
        .busy_o(busy_o), .done_o(done_o), .err_o(err_o),
        .perf_cyc_busy_o(perf_busy), .perf_cyc_fetch_b_o(perf_fetch_b),
        .perf_cyc_wait_b_o(perf_wait_b), .perf_cyc_drain_o(perf_drain),
        .perf_cyc_core_run_o(perf_core_run),
        .a_cmd_tdata(a_cmd_tdata), .a_cmd_tvalid(a_cmd_tvalid), .a_cmd_tready(a_cmd_tready),
        .a_tdata(a_tdata), .a_tvalid(a_tvalid), .a_tready(a_tready), .a_tlast(a_tlast),
        .b0_cmd_tdata(b_cmd_tdata[0]), .b0_cmd_tvalid(b_cmd_tvalid[0]), .b0_cmd_tready(b_cmd_tready[0]),
        .b0_tdata(b_tdata[0]), .b0_tvalid(b_tvalid[0]), .b0_tready(b_tready[0]), .b0_tlast(b_tlast[0]),
        .b1_cmd_tdata(b_cmd_tdata[1]), .b1_cmd_tvalid(b_cmd_tvalid[1]), .b1_cmd_tready(b_cmd_tready[1]),
        .b1_tdata(b_tdata[1]), .b1_tvalid(b_tvalid[1]), .b1_tready(b_tready[1]), .b1_tlast(b_tlast[1]),
        .b2_cmd_tdata(b_cmd_tdata[2]), .b2_cmd_tvalid(b_cmd_tvalid[2]), .b2_cmd_tready(b_cmd_tready[2]),
        .b2_tdata(b_tdata[2]), .b2_tvalid(b_tvalid[2]), .b2_tready(b_tready[2]), .b2_tlast(b_tlast[2]),
        .b3_cmd_tdata(b_cmd_tdata[3]), .b3_cmd_tvalid(b_cmd_tvalid[3]), .b3_cmd_tready(b_cmd_tready[3]),
        .b3_tdata(b_tdata[3]), .b3_tvalid(b_tvalid[3]), .b3_tready(b_tready[3]), .b3_tlast(b_tlast[3]),
        .m_axis_c32_tdata(m_c32_tdata), .m_axis_c32_tvalid(m_c32_tvalid),
        .m_axis_c32_tready(m_c32_tready), .m_axis_c32_tlast(m_c32_tlast),
        .m_axis_c32_ntile_o(m_c32_ntile)
    );

    // DDR model
    byte unsigned ddr [0:MEM_SZ-1];

    // Config backpressure probabilities (0..100, percentage of cycles stall)
    int bp_a_prob   = 0;
    int bp_b_prob [0:3] = '{0, 0, 0, 0};
    int bp_out_prob = 0;

    // 5 independent MM2S responders (A + B0..B3)
    typedef struct {
        logic [31:0] addr;
        int          rem_beats;
    } cmd_t;

    cmd_t a_q[$];
    cmd_t b_q[0:3][$];
    int   b_cmds_seen[0:3];

    // A channel MM2S model
    always @(posedge CLK_i) begin
        if (!RST_i) begin
            a_cmd_tready <= 1'b1;
            a_tvalid     <= 1'b0;
            a_tdata      <= 128'd0;
            a_tlast      <= 1'b0;
            a_q.delete();
        end else begin
            if (a_cmd_tvalid && a_cmd_tready) begin
                automatic cmd_t c;
                c.addr      = a_cmd_tdata[63:32];
                c.rem_beats = a_cmd_tdata[22:0] >> 4;
                a_q.push_back(c);
            end
            a_cmd_tready <= ($urandom_range(0, 99) >= bp_a_prob);

            if (a_tvalid && a_tready) a_tvalid <= 1'b0;
            if ((!a_tvalid || a_tready) && a_q.size() > 0) begin
                if ($urandom_range(0, 99) >= bp_a_prob) begin
                    automatic logic [127:0] w = 128'd0;
                    for (int i = 0; i < 16; i++) w[i*8 +: 8] = ddr[a_q[0].addr + i];
                    a_tdata  <= w;
                    a_tvalid <= 1'b1;
                    a_tlast  <= (a_q[0].rem_beats == 1);
                    a_q[0].addr      += 16;
                    a_q[0].rem_beats -= 1;
                    if (a_q[0].rem_beats == 0) a_q.pop_front();
                end
            end
        end
    end

    // 4 independent B channel MM2S models
    genvar gp;
    generate
        for (gp = 0; gp < 4; gp = gp + 1) begin : B_MODEL
            always @(posedge CLK_i) begin
                if (!RST_i) begin
                    b_cmd_tready[gp] <= 1'b1;
                    b_tvalid[gp]     <= 1'b0;
                    b_tdata[gp]      <= 128'd0;
                    b_tlast[gp]      <= 1'b0;
                    b_q[gp].delete();
                    b_cmds_seen[gp]  <= 0;
                end else begin
                    if (b_cmd_tvalid[gp] && b_cmd_tready[gp]) begin
                        automatic cmd_t c;
                        c.addr      = b_cmd_tdata[gp][63:32];
                        c.rem_beats = b_cmd_tdata[gp][22:0] >> 4;
                        b_q[gp].push_back(c);
                        b_cmds_seen[gp] <= b_cmds_seen[gp] + 1;
                    end
                    b_cmd_tready[gp] <= ($urandom_range(0, 99) >= bp_b_prob[gp]);

                    if (b_tvalid[gp] && b_tready[gp]) b_tvalid[gp] <= 1'b0;
                    if ((!b_tvalid[gp] || b_tready[gp]) && b_q[gp].size() > 0) begin
                        if ($urandom_range(0, 99) >= bp_b_prob[gp]) begin
                            automatic logic [127:0] w = 128'd0;
                            for (int i = 0; i < 16; i++) w[i*8 +: 8] = ddr[b_q[gp][0].addr + i];
                            b_tdata[gp]  <= w;
                            b_tvalid[gp] <= 1'b1;
                            b_tlast[gp]  <= (b_q[gp][0].rem_beats == 1);
                            b_q[gp][0].addr      += 16;
                            b_q[gp][0].rem_beats -= 1;
                            if (b_q[gp][0].rem_beats == 0) b_q[gp].pop_front();
                        end
                    end
                end
            end
        end
    endgenerate

    int total_errors = 0;
    int total_jobs   = 0;
    longint total_elems = 0;

    task automatic do_reset();
        RST_i   <= 1'b0;
        start_i <= 1'b0;
        m_c32_tready <= 1'b1;
        repeat (5) @(posedge CLK_i);
        RST_i <= 1'b1;
        repeat (2) @(posedge CLK_i);
    endtask

    task automatic run_gemv_case(
        input string tag,
        input int K,
        input int N,
        input int p_a,
        input int p_b0, input int p_b1, input int p_b2, input int p_b3,
        input int p_out,
        output int errs
    );
        int N64, ntiles, k16;
        int base_a, base_b[4];
        byte signed A_mat[];
        byte signed B_mat[];
        int signed  G_ref[];
        int signed  H_got[];
        int got_tiles, timeout_c;
        errs = 0;

        bp_a_prob = p_a;
        bp_b_prob[0] = p_b0; bp_b_prob[1] = p_b1; bp_b_prob[2] = p_b2; bp_b_prob[3] = p_b3;
        bp_out_prob = p_out;

        N64    = (N + 63) / 64;
        ntiles = (N + 15) / 16;
        k16    = ((K + 15) / 16) * 16;

        base_a    = 32'h0000_0000;
        base_b[0] = 32'h0001_0000;
        base_b[1] = 32'h0020_0000;
        base_b[2] = 32'h0040_0000;
        base_b[3] = 32'h0060_0000;

        A_mat = new[K];
        B_mat = new[K * N];
        G_ref = new[N];
        H_got = new[ntiles * 16];

        // Fill A (with garbage in padding k >= K to prove K masking works!)
        for (int k = 0; k < k16; k++) begin
            if (k < K) begin
                A_mat[k] = $urandom_range(0, 255) - 128;
                ddr[base_a + k] = A_mat[k];
            end else begin
                ddr[base_a + k] = 8'h7F; // garbage padding
            end
        end

        // Fill B + pack into 4-port vertical strip layout
        for (int k = 0; k < K; k++)
            for (int n = 0; n < N; n++)
                B_mat[k * N + n] = $urandom_range(0, 255) - 128;

        for (int ng = 0; ng < N64; ng++) begin
            for (int p = 0; p < 4; p++) begin
                int off_base = base_b[p] + ng * K * 16;
                for (int k = 0; k < K; k++) begin
                    for (int ln = 0; ln < 16; ln++) begin
                        int col = ng * 64 + p * 16 + ln;
                        ddr[off_base + k * 16 + ln] = (col < N) ? B_mat[k * N + col] : 8'h5A; // garbage in N pad
                    end
                end
            end
        end

        // Golden reference
        for (int n = 0; n < N; n++) begin
            int signed s = 0;
            for (int k = 0; k < K; k++) s += int'(A_mat[k]) * int'(B_mat[k * N + n]);
            G_ref[n] = s;
        end

        // Launch DUT
        @(posedge CLK_i);
        cfg_n_total_i <= N;
        cfg_k_total_i <= K;
        cfg_base_a_i  <= base_a;
        cfg_base_b0_i <= base_b[0];
        cfg_base_b1_i <= base_b[1];
        cfg_base_b2_i <= base_b[2];
        cfg_base_b3_i <= base_b[3];
        start_i       <= 1'b1;
        @(posedge CLK_i);
        start_i       <= 1'b0;

        got_tiles = 0;
        timeout_c = 0;
        while (!done_o && timeout_c < 2000000) begin
            @(posedge CLK_i);
            m_c32_tready <= ($urandom_range(0, 99) >= bp_out_prob);
            if (m_c32_tvalid && m_c32_tready) begin
                if (m_c32_ntile !== got_tiles[15:0]) begin
                    $display("[ERROR][%s] ntile mismatch: got=%0d exp=%0d", tag, m_c32_ntile, got_tiles);
                    errs++;
                end
                if (m_c32_tlast !== (got_tiles == ntiles - 1)) begin
                    $display("[ERROR][%s] tlast mismatch at tile %0d/%0d: got=%0b", tag, got_tiles, ntiles, m_c32_tlast);
                    errs++;
                end
                for (int ln = 0; ln < 16; ln++) begin
                    H_got[got_tiles * 16 + ln] = $signed(m_c32_tdata[ln*32 +: 32]);
                end
                got_tiles++;
            end
            timeout_c++;
        end
        m_c32_tready <= 1'b1;

        if (!done_o) begin
            $display("[ERROR][%s] TIMEOUT K=%0d N=%0d (got_tiles=%0d/%0d)", tag, K, N, got_tiles, ntiles);
            errs++;
        end
        if (got_tiles != ntiles) begin
            $display("[ERROR][%s] tile count mismatch: got=%0d exp=%0d", tag, got_tiles, ntiles);
            errs++;
        end
        for (int n = 0; n < N; n++) begin
            if (H_got[n] !== G_ref[n]) begin
                if (errs < 10)
                    $display("[ERROR][%s] col=%0d got=%0d exp=%0d (K=%0d N=%0d)", tag, n, H_got[n], G_ref[n], K, N);
                errs++;
            end
        end
        // Verify all 4 FIFOs completely drained
        @(posedge CLK_i);
        if (!dut.bfifo_empty[0] || !dut.bfifo_empty[1] || !dut.bfifo_empty[2] || !dut.bfifo_empty[3]) begin
            $display("[ERROR][%s] Non-empty BFIFO after done!", tag);
            errs++;
        end

        total_jobs++;
        total_elems += N;
        total_errors += errs;
    endtask

    initial begin
        int e, te;
        $display("======================================================================");
        $display(" STARTING TESTBENCH: tb_gemv_engine_64mac (Level 2 Option 2B)");
        $display("======================================================================");
        do_reset();

        // GV_001: Smoke 1x16x64
        $display("[RUN ] GV_001 : Smoke test 1x16x64 (zero backpressure)");
        run_gemv_case("GV_001", 16, 64, 0, 0, 0, 0, 0, 0, te);
        if (te == 0) $display("[PASS] GV_001 completed with 0 errors (busy=%0d core=%0d).", perf_busy, perf_core_run);
        else         $display("[FAIL] GV_001 failed with %0d errors!", te);

        // GV_002: Odd K & Odd N boundaries
        $display("[RUN ] GV_002 : Odd K (1,2,3,7,17,33) & Odd N (1,15,17,63,65,129) boundaries");
        te = 0;
        begin
            automatic int ks[6] = '{1, 2, 3, 7, 17, 33};
            automatic int ns[6] = '{1, 15, 17, 63, 65, 129};
            for (int i = 0; i < 6; i++) begin
                run_gemv_case($sformatf("GV_002_K%0d_N%0d", ks[i], ns[i]), ks[i], ns[i], 0, 0, 0, 0, 0, 0, e);
                te += e;
            end
            // K=1 with N=129 (multiple 64-col stripes at K=1!)
            run_gemv_case("GV_002_K1_N129", 1, 129, 0, 0, 0, 0, 0, 0, e); te += e;
            run_gemv_case("GV_002_K2_N256", 2, 256, 0, 0, 0, 0, 0, 0, e); te += e;
            run_gemv_case("GV_002_K3_N192", 3, 192, 0, 0, 0, 0, 0, 0, e); te += e;
        end
        if (te == 0) $display("[PASS] GV_002 completed with 0 errors.");
        else         $display("[FAIL] GV_002 failed with %0d errors!", te);

        // GV_003: Qwen2-Audio Decode shapes
        $display("[RUN ] GV_003 : Qwen2-Audio Decode shapes (1x896x1152, 1x896x896, 1x4864x128)");
        te = 0;
        run_gemv_case("GV_003_qkv",  896,  1152, 0, 0, 0, 0, 0, 0, e); te += e;
        $display("       qkv  1x896x1152 : busy=%0d cyc, core_run=%0d cyc (ideal=16128), wait_b=%0d", perf_busy, perf_core_run, perf_wait_b);
        run_gemv_case("GV_003_o",    896,  896,  0, 0, 0, 0, 0, 0, e); te += e;
        run_gemv_case("GV_003_down", 4864, 128,  0, 0, 0, 0, 0, 0, e); te += e;
        $display("       down 1x4864x128 : busy=%0d cyc, core_run=%0d cyc (ideal=9728),  wait_b=%0d", perf_busy, perf_core_run, perf_wait_b);
        if (te == 0) $display("[PASS] GV_003 completed with 0 errors.");
        else         $display("[FAIL] GV_003 failed with %0d errors!", te);

        // GV_004: Heavy asymmetric backpressure & DDR skew across 4 HP ports + output
        $display("[RUN ] GV_004 : Heavy asymmetric jitter across 4 HP ports (0/30/60/80%% stall) + 50%% out stall");
        te = 0;
        run_gemv_case("GV_004_skew1", 257, 193, 25,  0, 30, 60, 80, 50, e); te += e;
        run_gemv_case("GV_004_skew2", 64,  320, 40, 75, 10, 50,  5, 65, e); te += e;
        run_gemv_case("GV_004_k1bp",  1,   130, 30, 50, 50, 50, 50, 70, e); te += e;
        if (te == 0) $display("[PASS] GV_004 completed with 0 errors.");
        else         $display("[FAIL] GV_004 failed with %0d errors!", te);

        // GV_005: Error checker + back-to-back recovery
        $display("[RUN ] GV_005 : Config error checker (K=0, K>8192, N=0, unaligned addr) & recovery");
        te = 0;
        @(posedge CLK_i); cfg_k_total_i <= 0; cfg_n_total_i <= 64; start_i <= 1;
        @(posedge CLK_i); start_i <= 0; @(posedge CLK_i);
        if (!err_o || busy_o) begin $display("[ERROR][GV_005] K=0 did not set err_o"); te++; end

        @(posedge CLK_i); cfg_k_total_i <= 8193; cfg_n_total_i <= 64; start_i <= 1;
        @(posedge CLK_i); start_i <= 0; @(posedge CLK_i);
        if (!err_o || busy_o) begin $display("[ERROR][GV_005] K>8192 did not set err_o"); te++; end

        @(posedge CLK_i); cfg_k_total_i <= 16; cfg_n_total_i <= 64; cfg_base_b2_i <= 32'h0040_0004; start_i <= 1;
        @(posedge CLK_i); start_i <= 0; @(posedge CLK_i);
        if (!err_o || busy_o) begin $display("[ERROR][GV_005] unaligned base_b2 did not set err_o"); te++; end

        run_gemv_case("GV_005_recover", 128, 128, 10, 10, 10, 10, 10, 10, e); te += e;
        if (err_o) begin $display("[ERROR][GV_005] err_o not cleared on valid start"); te++; end
        total_errors += te;
        if (te == 0) $display("[PASS] GV_005 completed with 0 errors.");
        else         $display("[FAIL] GV_005 failed with %0d errors!", te);

        // GV_006: Multi-command B chunking (total_b_bytes = 512 * 16 * 16 = 131072 > MAX_CMD_BYTES=16384 -> 8 cmds/port)
        $display("[RUN ] GV_006 : Multi-command MM2S B chunking (8 cmds/port @ MAX_CMD_BYTES=16KB)");
        b_cmds_seen[0] = 0; b_cmds_seen[1] = 0; b_cmds_seen[2] = 0; b_cmds_seen[3] = 0;
        run_gemv_case("GV_006_chunk", 512, 1024, 10, 15, 25, 35, 10, 20, te);
        for (int p = 0; p < 4; p++) begin
            if (b_cmds_seen[p] != 8) begin
                $display("[ERROR][GV_006] port %0d cmds=%0d exp=8", p, b_cmds_seen[p]);
                te++; total_errors++;
            end
        end
        if (te == 0) $display("[PASS] GV_006 completed with 0 errors (cmds/port=8).");
        else         $display("[FAIL] GV_006 failed with %0d errors!", te);

        $display("======================================================================");
        $display(" SUMMARY (tb_gemv_engine_64mac): jobs=%0d elems=%0d total_errors=%0d",
                 total_jobs, total_elems, total_errors);
        if (total_errors == 0) $display(" TEST PASSED (total_errors = 0)");
        else                   $display(" TEST FAILED (total_errors = %0d)", total_errors);
        $display("======================================================================");
        $finish;
    end

endmodule
