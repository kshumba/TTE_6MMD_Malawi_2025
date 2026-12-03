* Set panel structure by facility

encode facility, gen(facility_encode)
xtset facility_encode

* Modified Poisson GEE with exchangeable correlation and robust SEs
xtgee retain12_24 i.sixmmd  ,   family(poisson) link(log) corr(exchangeable) vce(robust)

* Marginal RD from GEE via marginal standardization
margins r.sixmmd
