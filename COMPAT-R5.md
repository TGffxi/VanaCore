# Compatibility development: R5

R4 built successfully but caused a live regression (ordinary menu action Futae
could no longer execute). Rolling back to upstream 0.9.78 restored the action.
R4 is not approved for use.

R5 removes R4's broad inference that every non-injected mode-1 command is
chat input. Only the explicit Windower chat.input API sets the new provenance
tag. All other routes keep their upstream argument list. The event dispatcher
continues calling every registered subscriber, including after a prior
subscriber has blocked or modified an event. Documented blocking semantics
are unchanged; the shim itself adds no interception or action-specific filter.

The mode-1 inference is a candidate explanation of the regression, not a
confirmed live root cause. The precise full Windower 4 event ABI remains
incompletely verified. This is a conservative correction, not a claim of full
compatibility. No packet injection, graphics, saved settings or third-party
add-on implementation is changed. R2/R3 remain outside this build.

CI runs the actual compatibility Lua section with synthetic native/explicit
input and multiple handlers, plus upstream's existing pack tests, using the
release's own built LuaJIT. A successful CI run is not a live game test.
