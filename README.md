
# Nairobi Uber Fleet Partner Profitability Playbook: Zone & "Dead-Mile" Audit

> **An end-to-end cloud data analytics pipeline helping Nairobi ride-hailing fleet owners maximize driver net KES/hour and prevent daily remittance defaults by auditing traffic idling, fuel burn, and unpaid return ("dead-mile") trips.**

**Author:** Charmmaine Ngesa  
🔗 **[View Live Interactive 4-Chart Tableau Dashboard](https://public.tableau.com:9443/views/finalcapstoneproject_17964760969610/NairobiFleetPartnerAvailabilityPlaybook?:language=en-GB&:sid=&:redirect=auth&:display_count=n&:origin=viz_share_link)**

---

## 1. What is the problem you are solving?
In Nairobi, thousands of small-to-medium fleet investors purchase fuel-efficient vehicles (such as the Mazda Demio, Suzuki Alto, and Toyota Vitz) and lease them to Uber drivers under strict daily remittance targets (typically **KES 2,500–3,500 per day**). Despite steady rider demand, fleet owners face chronic **driver remittance defaults, high driver turnover, and accelerated vehicle wear-and-tear**.

* **Why Uber's Built-In Tools Don't Solve This:** Uber’s Fleet Portal tracks gross trip fares, trip counts, and online hours—it does **not** track petrol consumption, traffic idling waste, or unpaid return driving ("dead miles"). Furthermore, Uber’s marketplace algorithm prioritizes spreading cars across outer suburbs to keep rider wait times low, even if a driver sits idle for 30+ minutes after a drop-off.
* **The Operational Pain Point:** Drivers frequently chase high gross fares into low-density outer suburbs (such as *Karen* or *Syokimau*), only to burn half their profit driving back empty to commercial hotspots—or get trapped in peak-hour gridlock where Uber's per-minute rate fails to cover idling fuel burn.
* **Core Business Question:** Which Nairobi origin-destination corridors and shift windows generate the highest **True Net Profit per Hour (KES/hr)** after subtracting Uber's 25% service fee, outbound petrol burn, and unpaid dead-mile return costs?

---

## 2. What tools did you use?
To build an independent profitability audit without relying on restricted internal Uber data, I engineered an end-to-end cloud data pipeline across four core tools:

### A. Google Colab & Python (`requests`, `pandas`, `numpy`, `google.colab.userdata`)
* **Spatial & Road Network Modeling:** Built a Python pipeline covering **12 key Nairobi residential, commercial, and airport hubs** (*Westlands, Parklands, Kilimani, Upper Hill, Nairobi CBD, JKIA Airport, Imara Daima, South B, Roysambu, Syokimau, Karen, and Ruaka*) across **20 high-frequency corridors** and **4 daily shift windows** (*Morning Rush, Midday Off-Peak, Evening Rush, Night Shift*).
* **API Security & Spatial Enrichment:** Secured credentials via **Google Colab Secrets** (`google.colab.userdata`) and queried routing and OpenStreetMap Overpass commercial hotspot data (counting malls, hospitals, hotels, universities, and banks within 1.5 km of each stage) to score **Return-Ride Demand Probability**.
* **Dual-Leg & Rate-Card Engine:** Measured both the **paid outbound trip** and the **unpaid return ("dead-mile") trip** back to the nearest commercial core, applying Uber Kenya's published rate card (`KES 100 base + KES 32/km + KES 4/min`, minus 25% commission) and Nairobi fuel economics (`KES 180/L` at `14 km/L`).

### B. Microsoft Excel (`XLOOKUP`, Unit Economics Modeling, Data QA)
* **Relational Structuring & Auditing:** Organized the extracted dataset into normalized Fact (`fact_shift_simulations`, 80 rows) and Dimension (`dim_zones`, 12 rows) sheets using `XLOOKUP` to verify zone archetypes and hotspot density scores.
* **Target Feasibility Tagging:** Engineered break-even threshold flags (`>= KES 450/hr` net yield required to comfortably cover a KES 3,000 daily vehicle remittance plus driver take-home pay).

### C. SQL & Google BigQuery (Cloud Data Warehouse — Star Schema & Views)
* **Cloud Data Warehousing:** Architected a Star Schema dataset (`nairobi_fleet_dw`) in **Google BigQuery**, separating transactional shift simulations (`fact_shift_simulations`) from neighborhood attributes (`dim_zones`).
* **Production SQL Engineering:** Wrote BigQuery Standard SQL queries using Common Table Expressions (CTEs), `INNER JOIN`s, `SAFE_CAST`, `SAFE_DIVIDE`, `CASE` logic, and window functions (`RANK() OVER (...)`) to compute **Dead-Mile Fuel Percentage**, **Traffic Congestion Multipliers**, and **Shift Strategy Tiers** (*High-Yield Core*, *Volume Filler*, *Dead-Mile Trap*).
* **BI Materialization:** Saved transformed outputs as reusable BigQuery SQL Views (`vw_fleet_route_profitability` and `vw_shift_zone_matrix`).

### D. Tableau Public (4-Chart Executive Decision Dashboard)
Built an interactive **2×2 decision dashboard** featuring global strategy-tier filtering:
1. **Nairobi Drop-Off Zone Map:** Geographic view sizing Nairobi destinations by commercial hotspot density and coloring them by average net KES/hour.
2. **Gross Fare vs. True Net Hourly Profit Scatter Plot:** Exposes high-gross-fare trips (KES 800–1,200+) that collapse below **KES 250/hr** net yield once return dead miles are deducted.
3. **Nairobi Corridor Net KES/Hour Ranking Bar Chart:** Ranks all 20 corridors from highest (`KES 796.7/hr`) to lowest net hourly yield.
4. **Shift-by-Shift Zone Playbook Heatmap:** A `Zone × Shift Window` matrix guiding drivers and fleet managers on exact shift timing across all 4 daily windows.

---

## 3. What insights did you discover & what solutions do you offer?

### Key "Aha!" Moments (Grounded in Dashboard Findings)
1. **The "High-Fare Suburb Trap" (KES 1,150+ Gross Fare → KES 171.4/hr Net Yield):** Long trips into low-density outer suburbs (such as *Nairobi CBD → Syokimau* and *Westlands/Kilimani → Karen*) display high gross fares (**KES 730–1,160+**) on the Uber driver app, but low commercial hotspot density forces long empty return legs, collapsing effective net earnings to **KES 171.4–235/hr**—well below the **KES 450/hr** daily target threshold.
2. **Commercial Core & Feeder Corridors Dominate Net Yield (Up to KES 796.7/hr):** Direct corridors terminating in high-density commercial hubs—led by **`Westlands → Nairobi CBD` (KES 796.7/hr)**, **`Imara Daima → Nairobi CBD` (KES 676.1/hr)**, and **`Roysambu → Nairobi CBD` (KES 663.6/hr)**—outperform suburban runs by **3x–4x** because return-ride wait times stay minimal with zero dead-mile repositioning.
3. **Night Shift & Residential Origin Advantage (Up to KES 734.0/hr):** Across shift windows, **Night Shift** and **Evening Rush** departures from high-density residential hubs—such as **`Roysambu` (KES 734.0/hr Night Shift)**, **`Imara Daima` (KES 701.2/hr Night Shift)**, **`South B` (KES 689.5/hr Night Shift)**, and **`Ruaka` (KES 682.9/hr Night Shift)**—deliver peak hourly efficiency, whereas originating trips out of **Nairobi CBD during Midday Off-Peak** drops as low as **KES 106.2/hr** due to outward dead-mile exposure.

### Proposed Business Solutions
* **Structured Driver Shift Playbook:** Equip fleet drivers with a time-gated zone strategy:
  * **Morning & Evening Rush:** Prioritize high-density residential-to-commercial corridors (*Roysambu, Imara Daima, South B, Ruaka → Westlands / CBD / Upper Hill*) averaging **KES 540–639/hr**.
  * **Midday Off-Peak (10:00 AM – 4:00 PM):** Restrict drivers to high-density commercial loops (*Westlands, Parklands, Kilimani*) and avoid low-yield CBD-to-suburb departures unless paired with Uber’s *Destination Filter*.
  * **Night Shift:** Position vehicles in high-turnover residential and nightlife nodes (*Roysambu, Imara Daima, South B, JKIA*) where clear roads and surge pricing push yields above **KES 680–734/hr**.

---

## 4. How would a business benefit from your work?
* **Protects Fleet Investor Cash Flow:** Shifting driver hours away from **KES 171–235/hr Dead-Mile Traps** into **KES 600–796/hr High-Yield Core** routes increases net take-home pay by **KES 1,500+ per 10-hour shift**, ensuring reliable **KES 3,000/day** vehicle remittance payments.
* **Reduces Fuel Waste & Vehicle Wear:** Eliminating unproductive 9–14 km empty return legs cuts monthly petrol spend, brake wear, and servicing frequency across the fleet.
* **Scalable Cloud Analytics Pipeline:** Provides a repeatable **Google Colab → Excel → BigQuery SQL → Tableau** framework that can be updated whenever EPRA adjusts monthly Nairobi fuel prices or Uber updates local rate cards.

---

## Repository Structure & Data Dictionary

```text
├── notebooks/
│   └── 01_uber_fleet_api_pipeline.ipynb      # Google Colab Python extraction & rate-card model
├── data/
│   └── nairobi_uber_clean_data.xlsx          # Audited Fact (80 rows) & Dimension (12 rows) tables
├── sql/
│   └── bigquery_fleet_warehouse.sql          # BigQuery Star Schema & analytical SQL views
└── README.md
```

### Core Data Dictionary

| Field Name | Source | Description |
| :--- | :--- | :--- |
| `corridor_id` | Python / Excel | Unique identifier for Origin-Destination pair (e.g., `Westlands_TO_Nairobi_CBD`) |
| `shift_window` | Python | Time-of-day shift tier (`Morning_Rush`, `Midday_OffPeak`, `Evening_Rush`, `Night_Shift`) |
| `hotspot_density_score` | OpenStreetMap / API | Count of commercial demand anchors within 1.5 km of drop-off zone |
| `paid_distance_km` | Python / Routing | Road distance (km) of the paid outbound trip |
| `dead_mile_km` | Python / Routing | Estimated unpaid return distance (km) to the nearest commercial hotspot |
| `gross_uber_fare_kes` | Python / Excel | Simulated UberX trip fare (KES) based on distance, traffic duration, and surge |
| `net_trip_profit_kes` | Excel / BigQuery | `gross_uber_fare_kes` minus 25% Uber fee, outbound fuel, and dead-mile fuel |
| `net_kes_per_hour` | BigQuery SQL | True driver take-home earnings per hour including wait and dead-mile return time |
| `shift_strategy_tier` | BigQuery SQL | Actionable category (`High-Yield Core`, `Volume Filler`, `Dead-Mile Trap`) |
