# DC Food Access — EDA

_Generated:_  2026-04-30 03:42:52.450386 

## `acs_blockgroup_2023.geojson`  
**Rows:** 571  **Cols:** 11  
**Geometry:** POLYGON  

**Columns:**

# A tibble: 10 × 4
   col               type      n_unique pct_na
   <chr>             <chr>        <int>  <dbl>
 1 GEOID             character      571    0  
 2 NAME              character      571    0  
 3 median_hh_incomeE numeric        455   13  
 4 median_hh_incomeM numeric        453   20.5
 5 pop_totalE        numeric        481    0  
 6 pop_totalM        numeric        375    0  
 7 hh_no_vehicleE    character        1  100  
 8 hh_no_vehicleM    character        1  100  
 9 hh_totalE         character        1  100  
10 hh_totalM         character        1  100  

**Numeric summaries:**

# A tibble: 4 × 5
  col                 min     med    mean    max
  <chr>             <dbl>   <dbl>   <dbl>  <dbl>
1 median_hh_incomeE 12031 124669  129240. 250001
2 median_hh_incomeM  2853  40292.  46216. 176492
3 pop_totalE            0   1120    1177.   4612
4 pop_totalM           14    345     384.   1379

**Top categorical values (up to 5 cols, top 6 each):**


---

## `acs_tract_2023.geojson`  
**Rows:** 206  **Cols:** 25  
**Geometry:** POLYGON  

**Columns:**

# A tibble: 24 × 4
   col                   type      n_unique pct_na
   <chr>                 <chr>        <int>  <dbl>
 1 GEOID                 character      206    0  
 2 NAME                  character      206    0  
 3 median_hh_incomeE     numeric        195    2.4
 4 median_hh_incomeM     numeric        191    5.8
 5 pop_totalE            numeric        199    0  
 6 pop_totalM            numeric        171    0  
 7 pop_white_nhE         numeric        196    0  
 8 pop_white_nhM         numeric        171    0  
 9 pop_black_nhE         numeric        199    0  
10 pop_black_nhM         numeric        184    0  
11 pop_hispE             numeric        173    0  
12 pop_hispM             numeric        165    0  
13 pop_below_povertyE    numeric        188    0  
14 pop_below_povertyM    numeric        164    0  
15 pop_poverty_universeE numeric        198    0  
16 pop_poverty_universeM numeric        177    0  
17 hh_no_vehicleE        numeric        185    0  
18 hh_no_vehicleM        numeric        145    0  
19 hh_totalE             numeric        194    0  
20 hh_totalM             numeric        155    0  
21 hh_snapE              numeric        161    0  
22 hh_snapM              numeric        137    0  
23 hh_snap_universeE     numeric        194    0  
24 hh_snap_universeM     numeric        155    0  

**Numeric summaries:**

# A tibble: 22 × 5
   col                     min      med    mean    max
   <chr>                 <dbl>    <dbl>   <dbl>  <dbl>
 1 median_hh_incomeE     11094 111579   118622. 250001
 2 median_hh_incomeM      2778  28175    29927. 116856
 3 pop_totalE               17   3212.    3263.   7269
 4 pop_totalM               25    529      551.   1379
 5 pop_white_nhE             0   1115     1193.   4017
 6 pop_white_nhM             5    232      259.    748
 7 pop_black_nhE             0   1012.    1388.   4995
 8 pop_black_nhM             2    311      391.   1420
 9 pop_hispE                 0    286.     377.   2280
10 pop_hispM                14    168.     211.   1095
11 pop_below_povertyE        0    313      457.   2209
12 pop_below_povertyM        5    180.     248.   1026
13 pop_poverty_universeE    17   3129     3145.   7218
14 pop_poverty_universeM     5    526      548.   1379
15 hh_no_vehicleE            0    536.     560.   1790
16 hh_no_vehicleM           14    172.     181.    563
17 hh_totalE                 0   1555     1561.   3599
18 hh_totalM                 8    230      242.    825
19 hh_snapE                  0    111      207.   1037
20 hh_snapM                  2     84.5    105.    451
21 hh_snap_universeE         0   1555     1561.   3599
22 hh_snap_universeM         8    230      242.    825

**Top categorical values (up to 5 cols, top 6 each):**


---

## `farmers_markets.geojson`  
**Rows:** 70  **Cols:** 30  
**Geometry:** POINT  

**Columns:**

# A tibble: 29 × 4
   col              type      n_unique pct_na
   <chr>            <chr>        <int>  <dbl>
 1 NAME             character       70    0  
 2 ADDRESS          character       69    0  
 3 CITY             character       14    0  
 4 STATE            character        2    0  
 5 ZIPCODE          character       32    0  
 6 MD_COUNTY        character        3   78.6
 7 WARD             character        9   21.4
 8 ANC              character       35   21.4
 9 DAYS             character       15    0  
10 TIMES            character       29    0  
11 WEBSITE          character       39    5.7
12 BENEFITS         character       29    2.9
13 SOCIAL           character       32   15.7
14 STARTDATE        character       11    1.4
15 ENDDATE          character        8   21.4
16 METRO            character       37   40  
17 BUS              character       62    5.7
18 PARKING          character        6   44.3
19 MAR_ID           character       53   10  
20 MAR_MATCHADDRESS character       54   22.9
21 LONGITUDE        numeric         70    0  
22 LATITUDE         numeric         70    0  
23 X_COORDINATE     numeric         54    8.6
24 Y_COORDINATE     numeric         54    8.6
25 SE_ANNO_CAD_DATA character        1  100  
26 GLOBALID         character       70    0  
27 CREATED_DATE     numeric          4    0  
28 LAST_EDITED_DATE numeric         70    0  
29 OBJECTID         integer         70    0  

**Numeric summaries:**

# A tibble: 7 × 5
  col                   min      med     mean      max
  <chr>               <dbl>    <dbl>    <dbl>    <dbl>
1 LONGITUDE        -7.72e 1 -7.70e 1 -7.70e 1 -7.69e 1
2 LATITUDE          3.87e 1  3.89e 1  3.89e 1  3.91e 1
3 X_COORDINATE      3.90e 5  3.99e 5  3.99e 5  4.07e 5
4 Y_COORDINATE      1.29e 5  1.38e 5  1.38e 5  1.49e 5
5 CREATED_DATE      1.75e12  1.75e12  1.75e12  1.76e12
6 LAST_EDITED_DATE  1.76e12  1.76e12  1.76e12  1.76e12
7 OBJECTID          1   e 0  3.65e 1  5.17e 1  6.43e 2

**Top categorical values (up to 5 cols, top 6 each):**


- `NAME` —
# A tibble: 6 × 2
  NAME                                           n
  <chr>                                      <int>
1 Adams Morgan Farmers Market                    1
2 Arcadia MM at Community of Hope FHBC           1
3 Arcadia MM at Congress Hts Wellness Center     1
4 Arcadia Mobile Market at Bellevue Library      1
5 Arcadia Mobile Market at Deanwood              1
6 Arcadia Mobile Market at Edgewood              1

- `ADDRESS` —
# A tibble: 6 × 2
  ADDRESS                                                                      n
  <chr>                                                                    <int>
1 4400 36th St NW DC 20008                                                     2
2 (Unity Park) Euclid Street & Columbia Road                                   1
3 (William O Lockridge) Bellevue Neighborhood Library, 115 Atlantic Stree…     1
4 1 Veterans Pl, Silver Spring, MD                                             1
5 100 Block of R Street NW                                                     1
6 1098 New York Ave NW, Washington, DC 20001                                   1

- `CITY` —
# A tibble: 6 × 2
  CITY            n
  <chr>       <int>
1 Washington     55
2 Bethesda        2
3 Taloma Park     2
4 Brentwod        1
5 Cheverly        1
6 Chevy Chase     1

- `STATE` —
# A tibble: 2 × 2
  STATE     n
  <chr> <int>
1 DC       55
2 MD       15

- `ZIPCODE` —
# A tibble: 6 × 2
  ZIPCODE     n
  <chr>   <int>
1 20019       8
2 20002       6
3 20001       5
4 20008       5
5 20032       5
6 20011       4

---

## `gas_stations.geojson`  
**Rows:** 112  **Cols:** 19  
**Geometry:** POINT  

**Columns:**

# A tibble: 18 × 4
   col              type      n_unique pct_na
   <chr>            <chr>        <int>  <dbl>
 1 NAME             character       93    0  
 2 ADDRESS          character      112    0  
 3 PHONE            numeric        103    0  
 4 SSL              character      112    0.9
 5 WARD             character        8    0  
 6 NUMBER_OF_PUMPS  integer         21    0.9
 7 GIS_ID           character      112    0  
 8 LONGITUDE        numeric        112    0  
 9 LATITUDE         numeric        112    0  
10 ZIPCODE          character       20    0  
11 MAR_ID           integer        112    0  
12 XCOORD           numeric        112    0  
13 YCOORD           numeric        112    0  
14 SE_ANNO_CAD_DATA character        1  100  
15 GLOBALID         character      112    0  
16 CREATED          numeric          3   98.2
17 EDITED           numeric          3    0.9
18 OBJECTID         integer        112    0  

**Numeric summaries:**

# A tibble: 10 × 5
   col                  min      med     mean      max
   <chr>              <dbl>    <dbl>    <dbl>    <dbl>
 1 PHONE            2.02e 9  2.03e 9  2.49e 9  7.04e 9
 2 NUMBER_OF_PUMPS  4   e 0  1.6 e 1  1.60e 1  3.8 e 1
 3 LONGITUDE       -7.71e 1 -7.70e 1 -7.70e 1 -7.69e 1
 4 LATITUDE         3.88e 1  3.89e 1  3.89e 1  3.90e 1
 5 MAR_ID           3.72e 3  2.78e 5  2.32e 5  3.36e 5
 6 XCOORD           3.92e 5  4.00e 5  4.00e 5  4.06e 5
 7 YCOORD           1.28e 5  1.38e 5  1.38e 5  1.46e 5
 8 CREATED          1.69e12  1.69e12  1.69e12  1.69e12
 9 EDITED           1.69e12  1.69e12  1.69e12  1.69e12
10 OBJECTID         1   e 0  5.65e 1  6.03e 1  3.23e 2

**Top categorical values (up to 5 cols, top 6 each):**


- `NAME` —
# A tibble: 6 × 2
  NAME              n
  <chr>         <int>
1 Shell             7
2 Exxon             6
3 Sunoco            4
4 AAFES Express     2
5 BP                2
6 Mobil             2

- `ADDRESS` —
# A tibble: 6 × 2
  ADDRESS                         n
  <chr>                       <int>
1 1020 MICHIGAN AVENUE NE         1
2 103 4TH AVENUE SW               1
3 1201 BLADENSBURG ROAD NE        1
4 1201 PENNSYLVANIA AVENUE SE     1
5 1230 NEW YORK AVENUE NE         1
6 1231 NEW YORK AVENUE NE         1

- `SSL` —
# A tibble: 6 × 2
  SSL              n
  <chr>        <int>
1 0002    0803     1
2 0006    0810     1
3 0048    0007     1
4 0071    0819     1
5 0132    0233     1
6 0205    0066     1

- `WARD` —
# A tibble: 6 × 2
  WARD       n
  <chr>  <int>
1 Ward 5    33
2 Ward 7    23
3 Ward 4    16
4 Ward 2    11
5 Ward 3    10
6 Ward 6     8

- `GIS_ID` —
# A tibble: 6 × 2
  GIS_ID               n
  <chr>            <int>
1 GasStationPt_1       1
2 GasStationPt_10      1
3 GasStationPt_100     1
4 GasStationPt_101     1
5 GasStationPt_102     1
6 GasStationPt_103     1

---

## `grocery_stores.geojson`  
**Rows:** 93  **Cols:** 35  
**Geometry:** POINT  

**Columns:**

# A tibble: 34 × 4
   col              type      n_unique pct_na
   <chr>            <chr>        <int>  <dbl>
 1 STORENAME        character       35    0  
 2 ADDRESS          character       93    0  
 3 ZIPCODE          integer         19    0  
 4 PHONE            numeric         88    1.1
 5 WARD             character       10    0  
 6 SSL              character       92    0  
 7 NOTES            character       31   38.7
 8 PRESENT90        character        3   29  
 9 PRESENT95        character        3   29  
10 PRESENT00        character        3   29  
11 PRESENT05        character        3   29  
12 PRESENT08        character        3   29  
13 PRESENT09        character        3   26.9
14 PRESENT10        character        3   26.9
15 PRESENT11        character        3   26.9
16 PRESENT12        character        3   26.9
17 PRESENT13        character        3   26.9
18 PRESENT14        character        3   26.9
19 PRESENT15        character        3   26.9
20 PRESENT16        character        3   26.9
21 PRESENT17        character        3   26.9
22 PRESENT18        character        3   29  
23 PRESENT22        character        3    1.1
24 PRESENT23        character        2    0  
25 PRESENT24        character        2    0  
26 PRESENT25        character        2    0  
27 XCOORD           numeric         92    0  
28 YCOORD           numeric         92    0  
29 MAR_ID           integer         92    0  
30 SE_ANNO_CAD_DATA character        1  100  
31 GLOBALID         character       93    0  
32 CREATED          numeric          8    0  
33 EDITED           numeric          3    0  
34 OBJECTID         integer         93    0  

**Numeric summaries:**

# A tibble: 8 × 5
  col          min     med    mean     max
  <chr>      <dbl>   <dbl>   <dbl>   <dbl>
1 ZIPCODE  2.00e 4 2.00e 4 2.00e 4 2.00e 4
2 PHONE    2.03e 8 2.03e 9 2.28e 9 8.56e 9
3 XCOORD   3.92e 5 3.98e 5 3.98e 5 4.05e 5
4 YCOORD   1.29e 5 1.39e 5 1.39e 5 1.46e 5
5 MAR_ID   9.54e 3 2.89e 5 2.67e 5 3.35e 5
6 CREATED  1.66e12 1.66e12 1.67e12 1.75e12
7 EDITED   1.74e12 1.74e12 1.74e12 1.76e12
8 OBJECTID 6.41e 2 6.87e 2 7.84e 2 2.24e 3

**Top categorical values (up to 5 cols, top 6 each):**


- `STORENAME` —
# A tibble: 6 × 2
  STORENAME              n
  <chr>              <int>
1 Safeway               14
2 Streets Market         8
3 Whole Foods Market     8
4 Giant                  7
5 Yes! Organic           7
6 Trader Joe's           6

- `ADDRESS` —
# A tibble: 6 × 2
  ADDRESS                           n
  <chr>                         <int>
1 101 H STREET SE                   1
2 1050 BRENTWOOD ROAD NE            1
3 1100 4TH STREET SW                1
4 1101 25TH STREET NW               1
5 1201 1ST STREET NE                1
6 1221 MASSACHUSSETTS AVENUE NW     1

- `WARD` —
# A tibble: 6 × 2
  WARD       n
  <chr>  <int>
1 Ward 2    18
2 Ward 3    16
3 Ward 1    13
4 Ward 6    13
5 Ward 4    12
6 Ward 5    11

- `SSL` —
# A tibble: 6 × 2
  SSL              n
  <chr>        <int>
1 2674    0721     2
2 0025    0022     1
3 0033    0087     1
4 0054    7011     1
5 0068    0088     1
6 0070    0198     1

- `NOTES` —
# A tibble: 6 × 2
  NOTES                n
  <chr>            <int>
1  <NA>               36
2 " "                 27
3 "Georgetown"         2
4 "14th Street"        1
5 "14th Street NW"     1
6 "Adams Morgan"       1

---

## `liquor_cancelled.geojson`  
**Rows:** 467  **Cols:** 22  
**Geometry:** POINT  

**Columns:**

# A tibble: 21 × 4
   col               type      n_unique pct_na
   <chr>             <chr>        <int>  <dbl>
 1 LICENSE           character      467      0
 2 APPLICANT         character      440      0
 3 TRADE_NAME        character      430      0
 4 ADDRESS           character      392      0
 5 ZIPCODE           character       22      0
 6 MAR_WARD          character        8      0
 7 ANC               character       40      0
 8 SMD               character      131      0
 9 CLASS             character        5      0
10 TYPE              character       19      0
11 CANCELLATION_DATE numeric         82      0
12 REASON            character        1    100
13 XCOORD            numeric        392      0
14 YCOORD            numeric        392      0
15 LATITUDE          numeric        391      0
16 LONGITUDE         numeric        392      0
17 MAR_ID            integer        392      0
18 GLOBALID          character      467      0
19 CREATED           numeric          1      0
20 EDITED            numeric          1      0
21 OBJECTID          integer        467      0

**Numeric summaries:**

# A tibble: 9 × 5
  col                    min      med     mean      max
  <chr>                <dbl>    <dbl>    <dbl>    <dbl>
1 CANCELLATION_DATE  1.67e12  1.73e12  1.73e12  1.76e12
2 XCOORD             3.91e 5  3.98e 5  3.98e 5  4.07e 5
3 YCOORD             1.32e 5  1.38e 5  1.38e 5  1.46e 5
4 LATITUDE           3.89e 1  3.89e 1  3.89e 1  3.90e 1
5 LONGITUDE         -7.71e 1 -7.70e 1 -7.70e 1 -7.69e 1
6 MAR_ID             1.83e 3  2.74e 5  2.40e 5  3.36e 5
7 CREATED            1.76e12  1.76e12  1.76e12  1.76e12
8 EDITED             1.76e12  1.76e12  1.76e12  1.76e12
9 OBJECTID           4.63e 3  4.86e 3  4.86e 3  5.09e 3

**Top categorical values (up to 5 cols, top 6 each):**


- `ZIPCODE` —
# A tibble: 6 × 2
  ZIPCODE     n
  <chr>   <int>
1 20002      75
2 20001      62
3 20009      48
4 20003      35
5 20005      30
6 20007      26

- `MAR_WARD` —
# A tibble: 6 × 2
  MAR_WARD     n
  <chr>    <int>
1 Ward 2     163
2 Ward 6      74
3 Ward 1      72
4 Ward 5      68
5 Ward 3      41
6 Ward 4      22

- `ANC` —
# A tibble: 6 × 2
  ANC        n
  <chr>  <int>
1 ANC 2C    65
2 ANC 2B    31
3 ANC 1B    27
4 ANC 5D    26
5 ANC 6A    24
6 ANC 2E    21

- `SMD` —
# A tibble: 6 × 2
  SMD          n
  <chr>    <int>
1 SMD 2C02    27
2 SMD 2C01    23
3 SMD 5D01    17
4 SMD 1B02    13
5 SMD 8F02    13
6 SMD 1B08    11

- `CLASS` —
# A tibble: 5 × 2
  CLASS       n
  <chr>   <int>
1 C         306
2 B          68
3 A          34
4 Caterer    32
5 D          27

---

## `liquor_licenses.geojson`  
**Rows:** 2339  **Cols:** 40  
**Geometry:** POINT  

**Columns:**

# A tibble: 39 × 4
   col               type      n_unique pct_na
   <chr>             <chr>        <int>  <dbl>
 1 LICENSE           character     2339    0  
 2 APPLICANT         character     2174    0  
 3 TRADE_NAME        character     2136    0  
 4 CLASS             character        5    0  
 5 ADDRESS           character     1927    0  
 6 ZIPCODE           character       31    0  
 7 WARD              character        8    0  
 8 ANC               character       46    0  
 9 SMD               character      271    0  
10 STATUS            character        7    0  
11 TYPE              character       23    0  
12 BREW_PUB          character        2   99.5
13 ENTERTAINMENT     character        2   66.1
14 SALES_CONSUMPTION character        2   99.6
15 SIDEWALK_CAFE     character        2   77.8
16 SUMMER_GARDEN     character        2   79.4
17 TASTING           character        2   88.1
18 WINE_PUB          character        2   99.9
19 COVERCHARGE       character        2   90.5
20 DANCING           character        2   88.3
21 OFFPREMISESTORAGE character        2   97.2
22 STORAGEFACILITY   character        1  100  
23 DISTILLERY_PUB    character        2   99.9
24 TOTAL_CAPACITY    character      424   32.6
25 GAMES_OF_SKILL    character        2   98.5
26 SPORTS_WAGGERING  character        2   99.4
27 CARRYOUT_DELIVERY character        2   61.3
28 STREATERY         character        2   92.8
29 EXPIRATION_DATE   numeric         11    0  
30 CO_CAPACITY       character      420   37  
31 XCOORD            character     1917    0  
32 YCOORD            character     1919    0  
33 LONGITUDE         character     1926    0  
34 LATITUDE          character     1926    0  
35 MAR_ID            character     1927    0  
36 GLOBALID          character     2339    0  
37 CREATED           numeric          1    0  
38 EDITED            numeric          1    0  
39 OBJECTID          integer       2339    0  

**Numeric summaries:**

# A tibble: 4 × 5
  col                       min           med    mean           max
  <chr>                   <dbl>         <dbl>   <dbl>         <dbl>
1 EXPIRATION_DATE 1743393600000 1838088000000 1.83e12 1948507200000
2 CREATED         1764728087000 1764728087000 1.76e12 1764728087000
3 EDITED          1764728087000 1764728087000 1.76e12 1764728087000
4 OBJECTID                27521         28690 2.87e 4         29859

**Top categorical values (up to 5 cols, top 6 each):**


- `CLASS` —
# A tibble: 5 × 2
  CLASS       n
  <chr>   <int>
1 C        1549
2 A         340
3 B         253
4 Caterer   120
5 D          77

- `ZIPCODE` —
# A tibble: 6 × 2
  ZIPCODE     n
  <chr>   <int>
1 20001     311
2 20002     279
3 20009     241
4 20003     176
5 20007     142
6 20036     132

- `WARD` —
# A tibble: 6 × 2
  WARD       n
  <chr>  <int>
1 Ward 2   823
2 Ward 6   384
3 Ward 1   332
4 Ward 5   299
5 Ward 3   199
6 Ward 4   137

- `ANC` —
# A tibble: 6 × 2
  ANC        n
  <chr>  <int>
1 ANC 2C   300
2 ANC 2B   173
3 ANC 1B   127
4 ANC 2E   115
5 ANC 5D   113
6 ANC 6D   104

- `STATUS` —
# A tibble: 6 × 2
  STATUS                     n
  <chr>                  <int>
1 Active                  2196
2 Safekeeping               53
3 405.1 New Const           35
4 Issued                    31
5 404.2 Awaiting License    12
6 About to Expire           10

---

## `metro_bus_stops.geojson`  
**Rows:** 8296  **Cols:** 19  
**Geometry:** POINT  

**Columns:**

# A tibble: 18 × 4
   col              type      n_unique pct_na
   <chr>            <chr>        <int>  <dbl>
 1 REG_ID           integer       8296    0  
 2 BSTP_GEO_ID      integer       8173    0  
 3 BSTP_OPS_TCD     character        1    0  
 4 BSTP_EFF_DATE    numeric        303    0  
 5 AT_STR           character     4115    0  
 6 ON_STR           character     1273    0  
 7 BSTP_MSG_TEXT    character     5989    0  
 8 BSTP_LON         numeric       7960    0  
 9 BSTP_LAT         numeric       8029    0  
10 BSTP_OPS_FTU_TCD character        1    0  
11 SNOWPRIORITY     character        2   93.3
12 ROUTEID          character      336   69.1
13 BLOCKKEY         character     1765   69.3
14 SUBBLOCKKEY      character     1954   69.1
15 WARD_ID          character        9   66.2
16 SE_ANNO_CAD_DATA character        1  100  
17 GLOBALID         character     8296    0  
18 OBJECTID         integer       8296    0  

**Numeric summaries:**

# A tibble: 6 × 5
  col                min      med     mean       max
  <chr>            <dbl>    <dbl>    <dbl>     <dbl>
1 REG_ID         1.00e 6  3.00e 6  2.78e 6  1.000e 7
2 BSTP_GEO_ID    8.9 e 1  9.15e 3  1.19e 4  1.000e 5
3 BSTP_EFF_DATE -2.18e12  1.75e12  1.59e12  1.77 e12
4 BSTP_LON      -7.74e 1 -7.70e 1 -7.70e 1 -7.67 e 1
5 BSTP_LAT       3.87e 1  3.89e 1  3.89e 1  3.92 e 1
6 OBJECTID       4.16e 5  4.25e 5  4.25e 5  4.29 e 5

**Top categorical values (up to 5 cols, top 6 each):**


- `SNOWPRIORITY` —
# A tibble: 2 × 2
  SNOWPRIORITY     n
  <chr>        <int>
1 <NA>          7738
2 YES            558

- `WARD_ID` —
# A tibble: 6 × 2
  WARD_ID     n
  <chr>   <int>
1 <NA>     5496
2 5         468
3 8         412
4 7         411
5 2         388
6 4         342

---

## `metro_stations.geojson`  
**Rows:** 98  **Cols:** 13  
**Geometry:** POINT  

**Columns:**

# A tibble: 12 × 4
   col              type      n_unique pct_na
   <chr>            <chr>        <int>  <dbl>
 1 NAME             character       98    0  
 2 ADDRESS          character       98    0  
 3 LINE             character       15    0  
 4 TRAININFO_URL    character       98    0  
 5 WEB_URL          character       98    0  
 6 GIS_ID           character       98    0  
 7 MAR_ID           integer         40   60.2
 8 GLOBALID         character       98    0  
 9 OBJECTID         integer         98    0  
10 CREATED          numeric          2    0  
11 EDITED           numeric          4    0  
12 SE_ANNO_CAD_DATA character        1  100  

**Numeric summaries:**

# A tibble: 4 × 5
  col                min     med    mean           max
  <chr>            <dbl>   <dbl>   <dbl>         <dbl>
1 MAR_ID          277555 3.16e 5 3.09e 5        316437
2 OBJECTID           641 6.90e 2 6.92e 2           961
3 CREATED  1669840377000 1.67e12 1.67e12 1684907440000
4 EDITED   1669840377000 1.67e12 1.68e12 1710882695000

**Top categorical values (up to 5 cols, top 6 each):**


- `NAME` —
# A tibble: 6 × 2
  NAME                                    n
  <chr>                               <int>
1 Addison Road-Seat Pleasant              1
2 Anacostia                               1
3 Archives-Navy Memorial-Penn Quarter     1
4 Arlington Cemetery                      1
5 Ashburn                                 1
6 Ballston-MU                             1

- `ADDRESS` —
# A tibble: 6 × 2
  ADDRESS                                       n
  <chr>                                     <int>
1 100 ADDISON ROAD S., CAPITOL HEIGHTS, MD      1
2 1000 NORTH MEMORIAL DRIVE, ARLINGTON, VA      1
3 10300 ROCKVILLE PIKE, BETHESDA, MD            1
4 1101 HOWARD ROAD SE, WASHINGTON, DC           1
5 11171 GEORGIA AVENUE, SILVER SPRING, MD       1
6 1155 NEW JERSEY AVENUE SE, WASHINGTON, DC     1

- `LINE` —
# A tibble: 6 × 2
  LINE                     n
  <chr>                <int>
1 red                     24
2 green                   16
3 blue, orange, silver    11
4 silver                  11
5 orange                   8
6 blue, yellow             7

- `TRAININFO_URL` —
# A tibble: 6 × 2
  TRAININFO_URL                                                                n
  <chr>                                                                    <int>
1 https://www.wmata.com/js/nexttrain/nexttrain.html#A01,C01|Metro Center       1
2 https://www.wmata.com/js/nexttrain/nexttrain.html#A02|Farragut North         1
3 https://www.wmata.com/js/nexttrain/nexttrain.html#A03|Dupont Circle          1
4 https://www.wmata.com/js/nexttrain/nexttrain.html#A04|Woodley%20Park-Zo…     1
5 https://www.wmata.com/js/nexttrain/nexttrain.html#A05|Cleveland Park         1
6 https://www.wmata.com/js/nexttrain/nexttrain.html#A06|Van%20Ness-UDC         1

- `WEB_URL` —
# A tibble: 6 × 2
  WEB_URL                                                               n
  <chr>                                                             <int>
1 https://www.wmata.com/rider-guide/stations/addison-rd.cfm             1
2 https://www.wmata.com/rider-guide/stations/anacostia.cfm              1
3 https://www.wmata.com/rider-guide/stations/archives.cfm               1
4 https://www.wmata.com/rider-guide/stations/arlington-cemetery.cfm     1
5 https://www.wmata.com/rider-guide/stations/ashburn.cfm                1
6 https://www.wmata.com/rider-guide/stations/ballston.cfm               1

---

## `pharmacies.geojson`  
**Rows:** 131  **Cols:** 25  
**Geometry:** POINT  

**Columns:**

# A tibble: 24 × 4
   col               type      n_unique pct_na
   <chr>             <chr>        <int>  <dbl>
 1 NAME              character      129    0  
 2 LICENSE_NUMBER    character      131    0  
 3 FACTYPE           character        1  100  
 4 ADDRESS           character      129    0  
 5 ADDRESSLINE2      character       25   79.4
 6 CITY              character        1    0  
 7 STATE             character        1    0  
 8 ZIPCODE           character       24    0  
 9 PHONE             character       68    0  
10 WARD              character        8    0  
11 ANC               character       41    0  
12 SSL               character      123    0.8
13 SEASONAL          character        1  100  
14 H1N1              character        1  100  
15 XCOORD            numeric        126    0  
16 YCOORD            numeric        126    0  
17 MAR_ID            character      126    0  
18 GIS_ID            character        1  100  
19 GIS_LAST_MOD_DTTM numeric          1    0  
20 SE_ANNO_CAD_DATA  character        1  100  
21 GLOBALID          character      131    0  
22 CREATED           character        1  100  
23 EDITED            character        1  100  
24 OBJECTID          integer        131    0  

**Numeric summaries:**

# A tibble: 4 × 5
  col                   min     med    mean     max
  <chr>               <dbl>   <dbl>   <dbl>   <dbl>
1 XCOORD            3.91e 5 3.98e 5 3.98e 5 4.08e 5
2 YCOORD            1.29e 5 1.38e 5 1.38e 5 1.45e 5
3 GIS_LAST_MOD_DTTM 1.78e12 1.78e12 1.78e12 1.78e12
4 OBJECTID          1.14e 4 1.14e 4 1.14e 4 1.15e 4

**Top categorical values (up to 5 cols, top 6 each):**


- `NAME` —
# A tibble: 6 × 2
  NAME                                                  n
  <chr>                                             <int>
1 MT. PLEASANT CARE PHARMACY                            2
2 UNITY HEALTH CARE, INC. DBA UNITY HEALTH PHARMACY     2
3 35 K STREET PHARMACY                                  1
4 AIDS HEALTHCARE FOUNDATION DBA AHF PHARMACY           1
5 AIDS HEALTHCARE FOUNDATION, DBA AHF PHARMACY          1
6 ALPHA PEOPLES DRUGS                                   1

- `LICENSE_NUMBER` —
# A tibble: 6 × 2
  LICENSE_NUMBER     n
  <chr>          <int>
1 RX0000054          1
2 RX0000056          1
3 RX0000057          1
4 RX0000059          1
5 RX0000061          1
6 RX0000063          1

- `ADDRESS` —
# A tibble: 6 × 2
  ADDRESS                              n
  <chr>                            <int>
1 2150 PENNSYLVANIA AVE NW             2
2 3800 RESERVOIR RD NW                 2
3 1019 H ST NE                         1
4 102 IRVING STREET NW                 1
5 1037 BLADENSBURG RD. NE UNIT C-2     1
6 1050 BRENTWOOD RD NE                 1

- `ADDRESSLINE2` —
# A tibble: 6 × 2
  ADDRESSLINE2         n
  <chr>            <int>
1 <NA>               104
2 STE 100              2
3 STE 200              2
4 SUITE 100            2
5 110 IRVING ST NW     1
6 35 K ST NE           1

- `ZIPCODE` —
# A tibble: 6 × 2
  ZIPCODE     n
  <chr>   <int>
1 20002      14
2 20003      11
3 20010      10
4 20009       9
5 20032       9
6 20007       7

---

## `tree_canopy_cbg_2020.geojson`  
**Rows:** 571  **Cols:** 80  
**Geometry:** POLYGON  

**Columns:**

# A tibble: 79 × 4
   col              type      n_unique pct_na
   <chr>            <chr>        <int>  <dbl>
 1 STATEFP          character        1      0
 2 COUNTYFP         character        1      0
 3 TRACTCE          character      206      0
 4 BLKGRPCE         character        6      0
 5 GEOID            character      571      0
 6 NAMELSAD         character        6      0
 7 MTFCC            character        1      0
 8 FUNCSTAT         character        1      0
 9 ALAND            integer        571      0
10 AWATER           integer         78      0
11 INTPTLAT         character      571      0
12 INTPTLON         character      571      0
13 GID              integer        571      0
14 TOTAL_AC         numeric        556      0
15 LAND_AC          numeric        556      0
16 TCAN_AC          numeric        528      0
17 TCAN_PCT         numeric        547      0
18 VEG_AC           numeric        462      0
19 VEG_PCT          numeric        523      0
20 BLD_AC           numeric        485      0
21 BLD_PCT          numeric        532      0
22 TO_IA_AC         numeric        535      0
23 TO_IA_PCT        numeric        545      0
24 ROAD_AC          numeric        472      0
25 ROAD_PCT         numeric        496      0
26 PLOT_AC          numeric        339      0
27 PLOT_PCT         numeric        420      0
28 SWALK_AC         numeric        329      0
29 SWALK_PCT        numeric        434      0
30 OT_IA_AC         numeric        448      0
31 OT_IA_PCT        numeric        496      0
32 WAT_AC           numeric         70      0
33 WAT_PCT          numeric         93      0
34 SOIL_AC          numeric         51      0
35 SOIL_PCT         numeric         56      0
36 UTC_AC           numeric        528      0
37 UTC_PCT          numeric        548      0
38 PPA_V_AC         numeric        469      0
39 PPA_V_PCT        numeric        514      0
40 TO_PPA_AC        numeric        516      0
41 TO_PPA_PCT       numeric        516      0
42 PPA_IA_AC        numeric        418      0
43 PPA_IA_PCT       numeric        492      0
44 UN_V_AC          numeric        145      0
45 UN_V_PCT         numeric        178      0
46 TO_UN_AC         numeric        528      0
47 TO_UN_PCT        numeric        548      0
48 UN_IA_AC         numeric        530      0
49 UN_IA_PCT        numeric        540      0
50 UN_SL_AC         numeric         50      0
51 UN_SL_PCT        numeric         54      0
52 WTR_AC           numeric         70      0
53 WTR_PCT          numeric         72      0
54 UTC_AC_06        numeric        517      0
55 UTC_PCT_06       numeric        568      0
56 UTCAC0620        numeric        376      0
57 UTCPCT0620       numeric        571      0
58 UTC_AC_11        numeric        530      0
59 UTC_PCT_11       numeric        571      0
60 UTCAC1120        numeric        374      0
61 UTCPCT1120       numeric        571      0
62 UTC_AC_15        numeric        523      0
63 UTC_PCT_15       numeric        571      0
64 UTCAC1520        numeric        345      0
65 UTCPCT1520       numeric        571      0
66 ENRGY_CON        numeric        508      0
67 STRM_WTR         numeric        571      0
68 UHI              numeric        571      0
69 LAND_OWN         numeric        439      0
70 WLDLF_CON        numeric        292      0
71 OVERALL          numeric        571      0
72 LOW_UTC          numeric        548      0
73 POS_UTC          numeric        516      0
74 GIS_ID           character      571      0
75 SE_ANNO_CAD_DATA character        1    100
76 GLOBALID         character      571      0
77 SHAPE.AREA       integer          1      0
78 SHAPE.LEN        integer          1      0
79 OBJECTID         integer        571      0

**Numeric summaries:**

# A tibble: 66 × 5
   col              min         med        mean        max
   <chr>          <dbl>       <dbl>       <dbl>      <dbl>
 1 ALAND      16848     159587      277261.     6514228   
 2 AWATER         0          0       32767.     4996439   
 3 GID            1        286         286          571   
 4 TOTAL_AC       4.16      39.5        76.6       2844.  
 5 LAND_AC        4.16      39.4        68.7       1601.  
 6 TCAN_AC        0.12       9.81       25.6        647.  
 7 TCAN_PCT       0.74      25.6        28.4         88.0 
 8 VEG_AC         0.02       4.49       11.7        541.  
 9 VEG_PCT        0.08      10.8        12.0         43.9 
10 BLD_AC         0.87       8.47       10.7        147.  
11 BLD_PCT        2.27      20.6        22.6         58.9 
12 TO_IA_AC       3.16      22.5        31.2        608.  
13 TO_IA_PCT      6.25      58.5        58.0         97.1 
14 ROAD_AC        0.4        5.75        8.13       208.  
15 ROAD_PCT       2.06      14.5        14.6         37.7 
16 PLOT_AC        0          1.29        3.28       109.  
17 PLOT_PCT       0          3.25        4.64        31.6 
18 SWALK_AC       0.21       1.74        2.71       140.  
19 SWALK_PCT      0.19       4.34        5.17        18.7 
20 OT_IA_AC       0.12       4.47        6.38        97.7 
21 OT_IA_PCT      1.05      10.6        11.0         36.7 
22 WAT_AC         0          0           7.93      1243.  
23 WAT_PCT        0          0           1.50        66.6 
24 SOIL_AC        0          0           0.105       11.6 
25 SOIL_PCT       0          0           0.0757       3.59
26 UTC_AC         0.12       9.81       25.6        647.  
27 UTC_PCT        0.74      25.8        28.8         88.3 
28 PPA_V_AC       0.01       4.07       10.5        262.  
29 PPA_V_PCT      0.03       9.81       11.5         43.9 
30 TO_PPA_AC      0.56       8.06       16.4        405.  
31 TO_PPA_PCT     5.71      19.7        21.4         57.8 
32 PPA_IA_AC      0.27       3.23        5.87       142.  
33 PPA_IA_PCT     0.38       8.82        9.91        39.0 
34 UN_V_AC        0          0.04        1.17       277.  
35 UN_V_PCT       0          0.09        0.772       17.3 
36 TO_UN_AC       1.93      19.6        26.7        751.  
37 TO_UN_PCT      5.84      50.8        49.8         91.0 
38 UN_IA_AC       1.92      19.4        25.4        468.  
39 UN_IA_PCT      5.59      49.9        49.0         86.5 
40 UN_SL_AC       0          0           0.100       11.6 
41 UN_SL_PCT      0          0           0.0788       3.63
42 WTR_AC         0          0           7.93      1243.  
43 WTR_PCT        0          0           2.62       200.  
44 UTC_AC_06      0.12       8.83       24.9        646.  
45 UTC_PCT_06     0.350     23.5        26.9         87.4 
46 UTCAC0620    -71.9        0.59        0.734       44.6 
47 UTCPCT0620   -20.9        2.10        1.84        20.0 
48 UTC_AC_11      0.14       9.33       25.5        649.  
49 UTC_PCT_11     2.13      26.0        28.4         88.6 
50 UTCAC1120    -44.2        0.07        0.115       50.5 
51 UTCPCT1120   -21.3        0.206       0.336       14.4 
52 UTC_AC_15      0.05      10.1        26.6        657.  
53 UTC_PCT_15     0.707     26.2        29.3         90.0 
54 UTCAC1520    -44.8       -0.19       -0.978        7.49
55 UTCPCT1520   -13.3       -0.455      -0.531        6.86
56 ENRGY_CON      0          2.48        4.65        36.9 
57 STRM_WTR       0.440      8.93        9.95        39.0 
58 UHI           28.2       32.3        32.1         34.2 
59 LAND_OWN       0          0.400       2.55        50.9 
60 WLDLF_CON      0          0.0319      3.91        23.0 
61 OVERALL        5.30       7.17        7.22         9.56
62 LOW_UTC       11.7       74.2        71.2         99.3 
63 POS_UTC        5.71      19.7        21.4         57.8 
64 SHAPE.AREA     0          0           0            0   
65 SHAPE.LEN      0          0           0            0   
66 OBJECTID       1        286         286          571   

**Top categorical values (up to 5 cols, top 6 each):**


- `BLKGRPCE` —
# A tibble: 6 × 2
  BLKGRPCE     n
  <chr>    <int>
1 1          206
2 2          195
3 3          114
4 4           43
5 5           10
6 6            3

- `NAMELSAD` —
# A tibble: 6 × 2
  NAMELSAD          n
  <chr>         <int>
1 Block Group 1   206
2 Block Group 2   195
3 Block Group 3   114
4 Block Group 4    43
5 Block Group 5    10
6 Block Group 6     3

---

## `wards_2022.geojson`  
**Rows:** 8  **Cols:** 21  
**Geometry:** POLYGON  

**Columns:**

# A tibble: 20 × 4
   col              type      n_unique pct_na
   <chr>            <chr>        <int>  <dbl>
 1 WARD             integer          8    0  
 2 NAME             character        8    0  
 3 REP_NAME         character        8    0  
 4 WEB_URL          character        8    0  
 5 REP_PHONE        character        8    0  
 6 REP_EMAIL        character        8    0  
 7 REP_OFFICE       character        8    0  
 8 WARD_ID          character        8    0  
 9 LABEL            character        8    0  
10 STUSAB           character        1    0  
11 SUMLEV           character        1    0  
12 GEOID            character        8    0  
13 GEOCODE          character        8    0  
14 STATE            character        1    0  
15 OBJECTID         integer          8    0  
16 SHAPE.AREA       integer          1    0  
17 SHAPE.LEN        integer          1    0  
18 GLOBALID         character        8    0  
19 CREATED_DATE     character        1  100  
20 LAST_EDITED_DATE numeric          3   37.5

**Numeric summaries:**

# A tibble: 5 × 5
  col                        min     med    mean           max
  <chr>                    <dbl>   <dbl>   <dbl>         <dbl>
1 WARD                         1 4.5 e 0 4.5 e 0             8
2 OBJECTID                     1 4.5 e 0 4.5 e 0             8
3 SHAPE.AREA                   0 0       0                   0
4 SHAPE.LEN                    0 0       0                   0
5 LAST_EDITED_DATE 1701997684000 1.70e12 1.71e12 1736810686000

**Top categorical values (up to 5 cols, top 6 each):**


- `NAME` —
# A tibble: 6 × 2
  NAME       n
  <chr>  <int>
1 Ward 1     1
2 Ward 2     1
3 Ward 3     1
4 Ward 4     1
5 Ward 5     1
6 Ward 6     1

- `REP_NAME` —
# A tibble: 6 × 2
  REP_NAME                 n
  <chr>                <int>
1 Brianne Nadeau           1
2 Brooke Pinto             1
3 Charles Allen            1
4 Janeese Lewis George     1
5 Matthew Frumin           1
6 Trayon White, Sr.        1

- `WEB_URL` —
# A tibble: 6 × 2
  WEB_URL                                                                    n
  <chr>                                                                  <int>
1 https://dccouncil.us/council/brianne-nadeau                                1
2 https://dccouncil.us/council/kenyan-mcduffie                               1
3 https://dccouncil.us/council/vincent-gray                                  1
4 https://dccouncil.us/council/ward-4-councilmember-janeese-lewis-george     1
5 https://www.dccouncil.us/council/council-member-mary-m-cheh                1
6 https://www.dccouncil.us/council/councilmember-allen                       1

- `REP_PHONE` —
# A tibble: 6 × 2
  REP_PHONE          n
  <chr>          <int>
1 (202) 724-8028     1
2 (202) 724-8045     1
3 (202) 724-8052     1
4 (202) 724-8058     1
5 (202) 724-8062     1
6 (202) 724-8068     1

- `REP_EMAIL` —
# A tibble: 6 × 2
  REP_EMAIL                     n
  <chr>                     <int>
1 bnadeau@dccouncil.us          1
2 bpinto@dccouncil.us           1
3 callen@dccouncil.us           1
4 jlewisgeorge@dccouncil.us     1
5 mfrumin@dccouncil.gov         1
6 twhite@dccouncil.us           1

---

## `acs_federal_workers_tract.csv`  
**Rows:** 206  **Cols:** 6  

**Columns:**

# A tibble: 6 × 4
  col            type      n_unique pct_na
  <chr>          <chr>        <int>  <dbl>
1 GEOID          numeric        206      0
2 NAME           character      206      0
3 workers_totalE numeric        198      0
4 workers_totalM numeric        157      0
5 workers_fedE   numeric         90      0
6 workers_fedM   numeric         91      0

**Numeric summaries:**

# A tibble: 5 × 5
  col                    min           med          mean         max
  <chr>                <dbl>         <dbl>         <dbl>       <dbl>
1 GEOID          11001000101 11001006750.  11001010617.  11001980000
2 workers_totalE          17        1760.         1803.         5112
3 workers_totalM          25         350.          354.          925
4 workers_fedE             0          32            48.9         301
5 workers_fedM             3          36.5          51.0         346

**Top categorical values (up to 5 cols, top 6 each):**


---

## `bbl.csv`  
**Rows:** 260837  **Cols:** 45  

**Columns:**

# A tibble: 45 × 4
   col                            type      n_unique pct_na
   <chr>                          <chr>        <int>  <dbl>
 1 BILLING_ADDRESS                character    16854   74  
 2 BILLING_ADDRESS_CITY_STATE_ZIP character   150462    0.5
 3 AGENT_ENTITY                   character    53184   42.4
 4 AGENT_FIRST_NAME               character    18453   59.2
 5 AGENT_LAST_NAME                character    31400   59.2
 6 AGENT_MIDDLE_NAME              character     2339   92.3
 7 AGENT_PHONE                    character    59535   41  
 8 SITE_ADDRESS                   character    97446    0.2
 9 BBL_CITY_STATE_ZIP             character    11884    0.2
10 BILLING_NAME                   character   136983   24.9
11 CUSTOMER_NUMBER                numeric     255506    0  
12 DC_ADDR_FLAG                   character        2    0  
13 LICENSECATEGORY                character      128    0  
14 ENTITY_NAME                    character   136983   24.9
15 FIRST_NAME                     character    27818   55.9
16 LAST_NAME                      character    47790   55.9
17 DCS_ADD_DATE                   logical          1  100  
18 LICENSE_END_DATE               Date          2659    4.3
19 LICENSE_ISSUE_DATE             Date          4031    0  
20 LICENSE_START_DATE             Date          2173    5.5
21 LICENSE_CATEGORY_TEXT          character       16    0  
22 LICENSE_CATEGORY_CODE          numeric        128    0.1
23 LICENSESTATUS                  character       21    0  
24 PHONE_NUMBER                   character   102090   30  
25 CITY                           character     4012    0.2
26 STATE                          character      136    1  
27 ZIP                            character     6423    1  
28 BBL_LICENSE_FACT_ID            numeric     260837    0  
29 LATITUDE                       numeric      58006   20.3
30 LONGITUDE                      numeric      58064   20.3
31 XCOORD                         numeric      55976   20.3
32 YCOORD                         numeric      55982   20.3
33 ZIPCODE                        logical          1  100  
34 MARADDRESSREPOSITORYID         numeric      58279   20.3
35 WARD                           numeric          9   20.3
36 ANC                            character       47   20.3
37 SMD                            character      346   20.3
38 DISTRICT                       character        8   20.3
39 PSA                            numeric         58   20.3
40 NEIGHBORHOODCLUSTER            character       46   20.3
41 BUSINESSIMPROVEMENTDISTRICT    character       14   81.8
42 MAINSTREET                     logical          1  100  
43 DCS_LAST_MOD_DTTM              numeric         16    0  
44 GLOBALID                       character   260837    0  
45 OBJECTID                       numeric     260837    0  

**Numeric summaries:**

# A tibble: 12 × 5
   col                         min      med     mean      max
   <chr>                     <dbl>    <dbl>    <dbl>    <dbl>
 1 CUSTOMER_NUMBER         1   e 0  4.00e11  2.53e13  5.01e15
 2 LICENSE_CATEGORY_CODE   1.00e 3  5.00e 3  7.60e 3  5.01e 5
 3 BBL_LICENSE_FACT_ID     5.58e 8  5.58e 8  5.58e 8  5.58e 8
 4 LATITUDE                3.88e 1  3.89e 1  3.89e 1  3.90e 1
 5 LONGITUDE              -7.71e 1 -7.70e 1 -7.70e 1 -7.69e 1
 6 XCOORD                  3.90e 5  3.98e 5  3.99e 5  4.08e 5
 7 YCOORD                  1.27e 5  1.38e 5  1.38e 5  1.47e 5
 8 MARADDRESSREPOSITORYID -3.93e 4  2.40e 5  2.05e 5  3.58e 5
 9 WARD                    1   e 0  4   e 0  4.11e 0  8   e 0
10 PSA                     1.01e 2  3.04e 2  3.39e 2  7.08e 2
11 DCS_LAST_MOD_DTTM       1.78e12  1.78e12  1.78e12  1.78e12
12 OBJECTID                3.98e 8  3.98e 8  3.98e 8  3.98e 8

**Date ranges:**

# A tibble: 3 × 3
  col                min        max       
  <chr>              <date>     <date>    
1 LICENSE_END_DATE   1986-10-31 9999-09-09
2 LICENSE_ISSUE_DATE 2010-09-23 2026-04-28
3 LICENSE_START_DATE 1985-11-01 9999-09-09

**Top categorical values (up to 5 cols, top 6 each):**


- `DC_ADDR_FLAG` —
# A tibble: 2 × 2
  DC_ADDR_FLAG      n
  <chr>         <int>
1 Y            206473
2 N             54364

- `LICENSECATEGORY` —
# A tibble: 6 × 2
  LICENSECATEGORY                 n
  <chr>                       <int>
1 One Family Rental           66806
2 General Business Licenses   46565
3 Apartment                   22527
4 Home Improvement Salesman   14100
5 Gen Contr-Construction Mngr 12355
6 Charitable Solicitation     12164

- `LICENSE_CATEGORY_TEXT` —
# A tibble: 6 × 2
  LICENSE_CATEGORY_TEXT            n
  <chr>                        <int>
1 Housing: Residential         96364
2 General Business             60235
3 General Service and Repair   36791
4 Public Health Food Establish 22808
5 Motor Veh Sales Serv Repair  11185
6 General Sales                 9216

- `LICENSESTATUS` —
# A tibble: 6 × 2
  LICENSESTATUS               n
  <chr>                   <int>
1 Closed                  84785
2 Active                  64516
3 Referred to Enforcement 45019
4 Cancelled               36660
5 Expired                 16989
6 Ready to Renew           7804

- `STATE` —
# A tibble: 6 × 2
  STATE      n
  <chr>  <int>
1 DC    206209
2 MD     26278
3 VA     11467
4 <NA>    2532
5 NY      1553
6 CA      1538

---

## `noaa_dc_annual.csv`  
**Rows:** 153  **Cols:** 9  

**Columns:**

# A tibble: 9 × 4
  col           type      n_unique pct_na
  <chr>         <chr>        <int>  <dbl>
1 name          character        2      0
2 yr            numeric         86      0
3 prcp_in_total numeric        153      0
4 tmax_f_mean   numeric        153      0
5 tmin_f_mean   numeric        153      0
6 days_over_90  numeric         51      0
7 days_over_95  numeric         27      0
8 days_below_32 numeric         73      0
9 n_obs         numeric          7      0

**Numeric summaries:**

# A tibble: 8 × 5
  col              min    med    mean    max
  <chr>          <dbl>  <dbl>   <dbl>  <dbl>
1 yr            1941   1988   1988.   2026  
2 prcp_in_total    0     39.1   39.6    66.8
3 tmax_f_mean     39.4   66.5   66.4    77.9
4 tmin_f_mean     21.2   47.8   47.0    54.9
5 days_over_90     0     27     26.6    62  
6 days_over_95     0      7      8.12   29  
7 days_below_32    1     78     82.3   145  
8 n_obs           31    365    357.    366  

**Top categorical values (up to 5 cols, top 6 each):**


- `name` —
# A tibble: 2 × 2
  name                      n
  <chr>                 <int>
1 Reagan National (DCA)    86
2 Dulles (IAD)             67

---

## `noaa_dc_daily.csv`  
**Rows:** 54594  **Cols:** 9  

**Columns:**

# A tibble: 9 × 4
  col     type      n_unique pct_na
  <chr>   <chr>        <int>  <dbl>
1 station character        2    0  
2 name    character        2    0  
3 date    Date         30996    0  
4 prcp_mm numeric        338    0.2
5 snow_mm numeric        115    0.1
6 tmax_c  numeric        115    0.1
7 tmin_c  numeric        135    0.1
8 tmax_f  numeric        115    0.1
9 tmin_f  numeric        135    0.1

**Numeric summaries:**

# A tibble: 6 × 5
  col        min   med  mean   max
  <chr>    <dbl> <dbl> <dbl> <dbl>
1 prcp_mm   0      0    2.82 271  
2 snow_mm   0      0    1.24 572  
3 tmax_c  -14.4   20   19.2   40.6
4 tmin_c  -27.8    8.3  8.44  28.9
5 tmax_f    6.08  68   66.6  105. 
6 tmin_f  -18.0   46.9 47.2   84.0

**Date ranges:**

# A tibble: 1 × 3
  col   min        max       
  <chr> <date>     <date>    
1 date  1941-06-16 2026-04-26

**Top categorical values (up to 5 cols, top 6 each):**


- `station` —
# A tibble: 2 × 2
  station         n
  <chr>       <int>
1 USW00013743 30996
2 USW00093738 23598

- `name` —
# A tibble: 2 × 2
  name                      n
  <chr>                 <int>
1 Reagan National (DCA) 30996
2 Dulles (IAD)          23598

---

