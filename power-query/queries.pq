// =====================================================================
// HR Attrition Analysis — Power Query (M)
// Create a text parameter  DataFolder  = "C:\...\hr-attrition-analysis\data\"
// =====================================================================

// ---------- fnLoadCsv (helper function) ----------
(fileName as text) as table =>
let
    Source   = Csv.Document ( File.Contents ( DataFolder & fileName ),
                 [Delimiter = ",", Encoding = 65001, QuoteStyle = QuoteStyle.Csv] ),
    Promoted = Table.PromoteHeaders ( Source, [PromoteAllScalars = true] )
in
    Promoted

// ---------- Employees ----------
let
    Source = fnLoadCsv ( "Employees.csv" ),
    Typed  = Table.TransformColumnTypes ( Source, {
               {"EmployeeID", type text}, {"Gender", type text}, {"Age", Int64.Type},
               {"Department", type text}, {"JobRole", type text}, {"JobLevel", Int64.Type},
               {"Location", type text}, {"EducationLevel", type text},
               {"HireDate", type date}, {"TerminationDate", type date},
               {"AttritionType", type text}, {"AttritionReason", type text},
               {"MonthlySalaryINR", Currency.Type}, {"OverTime", type text},
               {"DistanceFromHomeKm", Int64.Type}, {"YearsSinceLastPromotion", Int64.Type},
               {"JobSatisfaction", Int64.Type}, {"WorkLifeBalance", Int64.Type},
               {"PerformanceRating", Int64.Type}, {"TrainingHoursLastYear", Int64.Type} }, "en-US" ),

    // blank strings → null so ISBLANK works in DAX
    Blanks = Table.ReplaceValue ( Typed, "", null, Replacer.ReplaceValue, {"AttritionType", "AttritionReason"} ),

    IsLeaver  = Table.AddColumn ( Blanks, "IsLeaver", each [TerminationDate] <> null, type logical ),
    TenureDays = Table.AddColumn ( IsLeaver, "TenureAtExitDays",
                   each if [TerminationDate] = null then null
                        else Duration.Days ( [TerminationDate] - [HireDate] ), Int64.Type ),

    AgeBand = Table.AddColumn ( TenureDays, "AgeBand", each
                if [Age] < 25 then "<25" else if [Age] < 30 then "25–29"
                else if [Age] < 35 then "30–34" else if [Age] < 45 then "35–44" else "45+", type text ),

    PromoBand = Table.AddColumn ( AgeBand, "PromotionBand", each
                  if [YearsSinceLastPromotion] >= 4 then "4+ yrs"
                  else if [YearsSinceLastPromotion] >= 2 then "2–3 yrs" else "0–1 yrs", type text ),

    CommuteBand = Table.AddColumn ( PromoBand, "CommuteBand", each
                    if [DistanceFromHomeKm] > 20 then "> 20 km" else "≤ 20 km", type text ),

    LevelGroup = Table.AddColumn ( CommuteBand, "LevelGroup", each
                   if [JobLevel] >= 3 then "L3+" else "L" & Text.From ( [JobLevel] ), type text ),

    SatLabel = Table.AddColumn ( LevelGroup, "SatisfactionLabel", each
                 {"1 Low", "2", "3", "4 High"}{[JobSatisfaction] - 1}, type text ),

    SalaryBand = Table.AddColumn ( SatLabel, "SalaryBand", each
                   if [MonthlySalaryINR] < 40000 then "< ₹40K"
                   else if [MonthlySalaryINR] < 80000 then "₹40–80K"
                   else if [MonthlySalaryINR] < 120000 then "₹80–120K" else "₹120K+", type text )
in
    SalaryBand

// ---------- DimDepartment ----------
let
    Source = fnLoadCsv ( "DimDepartment.csv" ),
    Typed  = Table.TransformColumnTypes ( Source, {
               {"DepartmentKey", Int64.Type}, {"Department", type text},
               {"DepartmentHead", type text}, {"CostCenter", type text} }, "en-US" )
in
    Typed
