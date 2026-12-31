# Battery energy custom field (Wh) for Redmine

Adds **Battery energy (Wh)** to the list of custom field formats, for teams that compare batteries, power banks and power stations sold with different voltages and units.

| You type | Stored | Shown |
|---|---|---|
| `100 Ah 12 V` | `1200` | 1200 Wh (100 Ah at 12 V) |
| `2 x 12.8 V 100 Ah` | `2560` | 2560 Wh (213.3 Ah at 12 V) |
| `20000 mAh 3.7 V` | `74` | 74 Wh (6.2 Ah at 12 V) |
| `1,2 kWh` | `1200` | 1200 Wh (100 Ah at 12 V) |

- reads Wh, kWh, Ah or mAh with V in either order, and a count in front (`2 x 12 V 100 Ah`); a number without a unit is watt-hours; comma or point
- amp-hours without a voltage are refused, because they do not say how much energy there is
- stores plain watt-hours, so filters ("between 1100 and 1300"), sorting and totals work as for a float field
- this is the nominal energy; usable share, inverter losses and temperature are not included
- text that cannot be read gives a validation error
- English and Lithuanian, no migrations, no extra gems

Tests run on Redmine 5.1, 6.0 and 6.1.

## Install

```sh
cd /path/to/redmine/plugins
git clone https://github.com/ello-lithuania/redmine_battery_field.git
```

Restart Redmine, then go to *Administration → Custom fields → New custom field* and choose **Battery energy (Wh)**.

## Uninstall

Delete the custom fields that use this format, remove `plugins/redmine_battery_field` and restart.

## Author

Made for the Lithuanian camping and outdoor shop [aktyviam.lt](https://aktyviam.lt/), written with the help of AI (Claude).

## License

MIT
