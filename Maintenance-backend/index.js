const express = require("express");
const bodyParser = require("body-parser");
const cors = require("cors");
const axios = require('axios');
const xml2js = require('xml2js');
const https = require('https');

const app = express();
const PORT = 8000;

app.use(cors());
app.use(bodyParser.json());

app.use((req, res, next) => {
    res.header("Access-Control-Allow-Origin", "*");
    res.header("Access-Control-Allow-Headers", "Origin, X-Requested-With, Content-Type, Accept");
    next();
});

app.post("/login", async (req, res) => {
    const { MAIN_ENGINEER, PASSWORD } = req.body;

    if (!MAIN_ENGINEER || !PASSWORD) {
        return res.status(400).json({
            success: false,
            message: "MAIN_ENGINEER and PASSWORD are required"
        });
    }

    try {
        const url = `http://AZKTLDS5CP.kcloud.com:8000/sap/opu/odata/sap/ZMAIN_SV_SRV/ZMAIN_LOGIN_SVSet(MAIN_ENGINEER='${MAIN_ENGINEER}',PASSWORD='${PASSWORD}')?$format=json`;

        const response = await axios({
            method: 'GET',
            url: url,
            headers: {
                'Authorization': 'Basic SzkwMTUwMzpQcmFkZWlzaDI5',
                'Accept': 'application/json'
            },
            httpsAgent: new https.Agent({ rejectUnauthorized: false })
        });

        const data = response.data.d;

        if (data && data.STATUS && data.STATUS.toLowerCase() === 'success') {
            return res.json({
                success: true,
                status: data.STATUS,
                main_engineer: data.MAIN_ENGINEER,
                timestamp: new Date().toISOString()
            });
        } else {
            return res.status(401).json({
                success: false,
                status: data?.STATUS || 'Failure',
                message: 'Invalid credentials'
            });
        }

    } catch (error) {
        console.error("Login request error:", error.message);
        if (error.response) {
            console.error("Status:", error.response.status);
            console.error("Data:", error.response.data);
        }

        res.status(500).json({
            success: false,
            message: "Login failed",
            error: error.response?.data || error.message
        });
    }
});

// OData Maintenance Notifications
app.post("/notifications", async (req, res) => {
    const plant = req.body.plant || '0001';

    try {
        // Direct GET request with JSON output
        const response = await axios({
            method: 'GET',
            url: `http://AZKTLDS5CP.kcloud.com:8000/sap/opu/odata/sap/ZMAIN_SV_SRV/ZMAIN_NOTI_SVSet?$filter=Iwerk eq '${plant}'&$format=json`,
            headers: {
                'Authorization': 'Basic SzkwMTUwMzpQcmFkZWlzaDI5',
                'Accept': 'application/json',
                'X-Requested-With': 'XMLHttpRequest'
            },
            httpsAgent: new https.Agent({
                rejectUnauthorized: false
            })
        });

        // Response is JSON already — no xml2js parsing needed
        const entries = response.data.d?.results?.map(noti => ({
            qmnum: noti.Qmnum,
            iwerk: noti.Iwerk,
            iloan: noti.Iloan,
            equnr: noti.Equnr,
            ingrp: noti.Ingrp,
            ausvn: noti.Ausvn,
            qmart: noti.Qmart,
            auztv: noti.Auztv,
            artpr: noti.Artpr,
            qmtxt: noti.Qmtxt,
            priok: noti.Priok || '',
            arbplwerk: noti.Arbplwerk,
            swerk: noti.swerk,
            qmdab: noti.Qmdab
        })) || [];

        res.json({
            success: true,
            plant: plant,
            count: entries.length,
            notifications: entries,
            timestamp: new Date().toISOString()
        });

    } catch (error) {
        console.error("Request error:", error.message);
        if (error.response) {
            console.error("Response status:", error.response.status);
            console.error("Response data:", error.response.data);
        }
        res.status(500).send({
            success: false,
            error: "Request failed",
            message: error.response?.data || error.message
        });
    }
});

// OData Maintenance WorkOrder
app.post("/workorder", async (req, res) => {
    const plant = req.body.plant || '0001';

    // Default plant if not provided
    //const plant = werks || '0001';

    try {
        // Step 1: Get CSRF token
        const tokenResponse = await axios({
            method: 'GET',
            url: 'http://AZKTLDS5CP.kcloud.com:8000/sap/opu/odata/sap/ZMAIN_SV_SRV/ZMAIN_WO_SVSet',
            headers: {
                'Authorization': 'Basic SzkwMTUwMzpQcmFkZWlzaDI5',
                'X-CSRF-Token': 'Fetch'
            },
            httpsAgent: new https.Agent({ rejectUnauthorized: false })
        });

        const csrfToken = tokenResponse.headers['x-csrf-token'];
        const cookies = tokenResponse.headers['set-cookie'];

        // Step 2: Get Maintenance Workorders for the plant
        const response = await axios({
            method: 'GET',
            url: `http://AZKTLDS5CP.kcloud.com:8000/sap/opu/odata/sap/ZMAIN_SV_SRV/ZMAIN_WO_SVSet?$filter=Werks eq '${plant}'`,
            headers: {
                'Authorization': 'Basic SzkwMTUwMzpQcmFkZWlzaDI5',
                'Accept': 'application/xml',
                'X-Requested-With': 'XMLHttpRequest',
                'X-CSRF-Token': csrfToken,
                'Cookie': cookies ? cookies.join('; ') : ''
            },
            httpsAgent: new https.Agent({ rejectUnauthorized: false })
        });

        // Step 3: Parse XML response
        const parser = new xml2js.Parser({
            explicitArray: false,
            ignoreAttrs: false,
            tagNameProcessors: [xml2js.processors.stripPrefix]
        });

        const result = await parser.parseStringPromise(response.data);

        let entries = [];
        if (result.feed && result.feed.entry) {
            const feedEntries = Array.isArray(result.feed.entry) ? result.feed.entry : [result.feed.entry];

            entries = feedEntries.map(entry => {
                const properties = entry.content.properties;
                return {
                    aufnr: properties.Aufnr,        // Work Order Number
                    auart: properties.Auart,        // Order Type
                    ktext: properties.Ktext,        // Description
                    autyp: properties.Autyp,        // Order Category
                    bukrs: properties.Bukrs,        // Company Code
                    sowrk: properties.Sowrk,        // Plant Section
                    werks: properties.Werks,        // Plant
                    kappl: properties.Kappl,        // Application
                    kalsm: properties.Kalsm,        // Calculation Schema
                    vaplz: properties.Vaplz,        // Planning Plant
                    kostl: properties.Kostl,        // Cost Center
                    erdat: properties.Erdat,        // Created On
                    objnr: properties.Objnr,        // Object Number
                    kokrs: properties.Kokrs         // Controlling Area
                };
            });
        }

        res.json({
            success: true,
            plant: plant,
            count: entries.length,
            notifications: entries,
            timestamp: new Date().toISOString()
        });

    } catch (error) {
        console.error("Request error:", error.message);
        if (error.response) {
            console.error("Response status:", error.response.status);
            console.error("Response data:", error.response.data);
        }
        return res.status(500).send({
            success: false,
            error: "Request failed",
            message: error.response?.data || error.message
        });
    }
});

//PLANTLIST (PLANT1)
app.post("/plantlist", async (req, res) => {
    const { engineer } = req.query;

    // Default engineer ID if not provided
    const mainEngineer = engineer || '00000001';

    try {
        // Step 1: Get CSRF Token
        const tokenResponse = await axios({
            method: 'GET',
            url: `http://AZKTLDS5CP.kcloud.com:8000/sap/opu/odata/sap/ZMAIN_SV_SRV/ZMAIN_PLANT_SVSet?$format=json`,
            headers: {
                'Authorization': 'Basic SzkwMTUwMzpQcmFkZWlzaDI5',
                'X-CSRF-Token': 'Fetch'
            },
            httpsAgent: new https.Agent({ rejectUnauthorized: false })
        });

        const csrfToken = tokenResponse.headers['x-csrf-token'];
        const cookies = tokenResponse.headers['set-cookie'];

        // Step 2: Make actual data call with MainEngineer filter
        const response = await axios({
            method: 'GET',
            url: `http://AZKTLDS5CP.kcloud.com:8000/sap/opu/odata/sap/ZMAIN_SV_SRV/ZMAIN_PLANT_SVSet?$filter=MainEngineer eq '${mainEngineer}'&$format=json`,
            headers: {
                'Authorization': 'Basic SzkwMTUwMzpQcmFkZWlzaDI5',
                'Accept': 'application/json',
                'X-Requested-With': 'XMLHttpRequest',
                'X-CSRF-Token': csrfToken,
                'Cookie': cookies ? cookies.join('; ') : ''
            },
            httpsAgent: new https.Agent({ rejectUnauthorized: false })
        });

        // Step 3: Extract and structure data
        const entries = response.data?.d?.results || [];

        const plantList = entries.map(item => ({
            main_engineer: item.MainEngineer,
            werks: item.Werks
        }));

        // Step 4: Return to frontend
        res.json({
            success: true,
            engineer: mainEngineer,
            count: plantList.length,
            plants: plantList,
            timestamp: new Date().toISOString()
        });

    } catch (error) {
        console.error("Plant List error:", error.message);
        if (error.response) {
            console.error("Status:", error.response.status);
            console.error("Data:", error.response.data);
        }
        res.status(500).json({
            success: false,
            error: "Failed to retrieve plant list",
            message: error.response?.data || error.message
        });
    }
});

app.post("/plantdetails", async (req, res) => {
    const plant = req.body.plant || '0001'; // ✅ now reading from body

    try {
        // Step 1: Get CSRF token
        const tokenResponse = await axios({
            method: 'GET',
            url: 'http://AZKTLDS5CP.kcloud.com:8000/sap/opu/odata/sap/ZMAIN_SV_SRV/ZMAIN_PLANT2_SVSet',
            headers: {
                'Authorization': 'Basic SzkwMTUwMzpQcmFkZWlzaDI5',
                'X-CSRF-Token': 'Fetch'
            },
            httpsAgent: new https.Agent({ rejectUnauthorized: false })
        });

        const csrfToken = tokenResponse.headers['x-csrf-token'];
        const cookies = tokenResponse.headers['set-cookie'];

        // Step 2: Get Plant Details for the plant
        const response = await axios({
            method: 'GET',
            url: `http://AZKTLDS5CP.kcloud.com:8000/sap/opu/odata/sap/ZMAIN_SV_SRV/ZMAIN_PLANT2_SVSet?$filter=Werks eq '${plant}'`,
            headers: {
                'Authorization': 'Basic SzkwMTUwMzpQcmFkZWlzaDI5',
                'Accept': 'application/xml',
                'X-Requested-With': 'XMLHttpRequest',
                'X-CSRF-Token': csrfToken,
                'Cookie': cookies ? cookies.join('; ') : ''
            },
            httpsAgent: new https.Agent({ rejectUnauthorized: false })
        });

        // Step 3: Parse XML response
        const parser = new xml2js.Parser({
            explicitArray: false,
            ignoreAttrs: false,
            tagNameProcessors: [xml2js.processors.stripPrefix]
        });

        const result = await parser.parseStringPromise(response.data);

        let entries = [];
        if (result.feed && result.feed.entry) {
            const feedEntries = Array.isArray(result.feed.entry) ? result.feed.entry : [result.feed.entry];

            entries = feedEntries.map(entry => {
                const properties = entry.content.properties;
                return {
                    main_engineer: properties.Main_Engineer,
                    werks: properties.Werks,
                    name1: properties.Name1,
                    ort01: properties.Ort01,
                    stras: properties.Stras
                };
            });
        }

        res.json({
            success: true,
            plant: plant,
            count: entries.length,
            plants: entries,
            timestamp: new Date().toISOString()
        });

    } catch (error) {
        console.error("Plant request error:", error.message);
        if (error.response) {
            console.error("Response status:", error.response.status);
            console.error("Response data:", error.response.data);
        }
        return res.status(500).send({
            success: false,
            error: "Request failed",
            message: error.response?.data || error.message
        });
    }
});



// Start server
app.listen(PORT, () => {
    console.log(`SAP Maintenance Login API server running on port ${PORT}`);
});

module.exports = app;