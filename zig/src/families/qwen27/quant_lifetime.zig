const mtl = @import("metal");

pub fn setResident(k: anytype, hook: ?mtl.ResidencySet.Follow) void {
    var it = k.lanes.valueIterator();
    while (it.next()) |p| {
        if (k.residency) |f| mtl.resident.fields.apply(p, f, false);
        if (hook) |f| mtl.resident.fields.apply(p, f, true);
    }
    if (k.tfq3) |*t| {
        if (k.residency) |f| t.setResident(f, false);
        if (hook) |f| t.setResident(f, true);
    }
    k.residency = hook;
}

pub fn deinit(k: anytype) void {
    k.setResident(null);
    if (k.tfq3) |*t| t.deinit();
    if (k.row_pipelines) |*pipelines| pipelines.deinit();
    if (k.simd) |*pipelines| pipelines.deinit();
    if (k.simd_bits) |*pipelines| pipelines.deinit();
    k.twins.deinit(k.allocator);
    k.bit_twins.deinit(k.allocator);
    k.pair_twins.deinit(k.allocator);
    k.half_twins.deinit(k.allocator);
    k.sum_twins.deinit(k.allocator);
    if (k.fits_words) |b| b.deinit();
    if (k.prep_words) |b| b.deinit();
    if (k.sum_words) |b| b.deinit();
    var lane_it = k.lanes.valueIterator();
    while (lane_it.next()) |p| p.deinit();
    k.lanes.deinit(k.allocator);
    if (k.qks) |*q| q.deinit();
    var it = k.cache.valueIterator();
    while (it.next()) |p| p.deinit();
    k.cache.deinit(k.allocator);
    if (comptime @hasDecl(@import("core"), "sensenova_loop")) {
        if (k.sn) |*s| s.deinit();
    }
}
