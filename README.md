
# Auction Management System
This is a real-time auction website made using ASP.NET Web Forms, C#, and SQL Server.
Users can:
* Register and login
* Create auctions
* Upload item pictures from device
* Place bids
* View auctions and bid history

Admins can:
* Verify auction items
* Approve or reject listings
* Manage auctions
---

# How to Run the Project
## Step 1: Install Required Software
Install:
* Visual Studio
* SQL Server
* SQL Server Management Studio (SSMS)
* IIS
  
# Step 2: Create Database
1. Open SSMS.
CREATE DATABASE AuctionDB;
3. Run all SQL files used in the project.
   
# Step 3: Configure Connection String
Open `Web.config`.
Find the connection string section and replace it with your SQL Server details.
Example:
```xml id="8vlmxn"
<connectionStrings>
    <add name="AuctionDBConnectionString"
         connectionString="Data Source=.;Initial Catalog=AuctionDB;Integrated Security=True"
         providerName="System.Data.SqlClient"/>
</connectionStrings>

# Step 4: Open Project
1. Open Visual Studio.
2. Open the project solution.
3. Build the project.

# Step 5: Enable IIS
1. Open Control Panel.
2. Open "Turn Windows features on or off".
3. Enable:
* Internet Information Services
* IIS Management Console
* ASP.NET

# Step 6: Publish the Project
1. Select "Folder".
2. Choose a folder.
3. Click Publish.

# Step 8: Add Website in IIS
1. Open IIS Manager.
2. Right click "Sites".
3. Click "Add Website".
4. Fill:
* Site Name: AuctionSystem
* Physical Path: your published folder
* Port: 8080

# Step 9: Open Website

# Main Features
* Real-time bidding
* Admin verification system
* Image upload from device
* Auction timer
* Bid history
* User profiles
* Session-based login

# Technologies Used
* ASP.NET Web Forms
* C#
* SQL Server
* ADO.NET
* HTML/CSS
* JavaScript
* IIS
