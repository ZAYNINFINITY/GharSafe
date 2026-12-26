function results = testApplicationConfig()
%TESTAPPLICATIONCONFIG Verify menu parameter structs drive scenario results.

c = {};

water = pWater();
waterBase = runModule(water);
water.Qin = water.Qin + 1;
water.X0 = water.X0 + 1;
waterChanged = runModule(water);
c{end+1} = ghCheck('Water module uses configured volume and chlorine inputs', ...
    waterChanged.volume.params.Qin == water.Qin && ...
    waterChanged.chlorine.params.R0 == water.X0 && ...
    waterChanged.volume.series.exact(end) ~= waterBase.volume.series.exact(end) && ...
    waterChanged.chlorine.series.exact(end) ~= waterBase.chlorine.series.exact(end), ...
    'Changing pWater inputs did not change the corresponding MATLAB results');

medicine = pMedicine();
medicineBase = runModule(medicine);
medicine.X0 = medicine.X0 + 1;
medicineChanged = runModule(medicine);
c{end+1} = ghCheck('Medication module uses configured concentration inputs', ...
    medicineChanged.normal.series.exact(1) == medicine.X0 && ...
    medicineChanged.normal.series.exact(end) ~= medicineBase.normal.series.exact(end), ...
    'Changing pMedicine.X0 did not change the MATLAB concentration result');

results = [c{:}].';
results = results(:);
end
