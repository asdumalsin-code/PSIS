# Property Supply Inventory System V1

Simplified one-PC desktop application for Supply personnel.

This V1 removes the employee browser portal and focuses on a local Python desktop app with:

- Supplies Description and Details (SDD)
- General categories
- Sub-categories tied to general categories
- Units
- Employees
- Stock In
- RIS issuance
- DOCX template-based printing

## Run In Development

```powershell
cd "E:\Documents\Inventory Consumables\PropertySupplyInvetorySystem_V1"
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
.\.venv\Scripts\python.exe -m src.main
```

The app creates `property_supply_inventory_v1.db` automatically.

Generated RIS files are saved to:

```text
Generated\RIS
```

## Template

The RIS template is retained here:

```text
Templates\CONSUMABLES\RIS_Template.docx
```

## Generated ID Formats

- RIS Number: `YYYY-MM-####`, based on Request Date. The number continues through the year and resets every new year.
- Series Number: currently `MM-YY-###`, based on Request Date. The number resets every new month.
- Stock ID: `STK-YYYY-####`, based on Stock In timestamp year. The number continues through the year.
