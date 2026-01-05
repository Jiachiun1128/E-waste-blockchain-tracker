'use strict';

const { Contract } = require('fabric-contract-api');

class EWasteContract extends Contract {

    async initLedger(ctx) {
        console.info('============= START : Initialize Ledger ===========');
        const devices = [
            {
                deviceId: 'DEVICE001',
                type: 'Smartphone',
                brand: 'SampleBrand',
                model: 'Model-X1',
                serialNumber: 'SN123456789',
                status: 'registered',
                currentOwner: 'Producer',
                ownershipHistory: [
                    {
                        owner: 'Producer',
                        timestamp: new Date().toISOString(),
                        location: 'Manufacturing Plant'
                    }
                ],
                metadata: {
                    weight: '150g',
                    materials: 'Aluminum, Glass, Lithium',
                    registrationDate: new Date().toISOString()
                }
            }
        ];

        for (let i = 0; i < devices.length; i++) {
            devices[i].docType = 'device';
            await ctx.stub.putState(devices[i].deviceId, Buffer.from(JSON.stringify(devices[i])));
            console.info('Added <--> ', devices[i]);
        }
        console.info('============= END : Initialize Ledger ===========');
    }

    async registerDevice(ctx, deviceId, type, brand, model, serialNumber, owner, location, weight, materials) {
        console.info('============= START : Register Device ===========');

        const device = {
            deviceId,
            type,
            brand,
            model,
            serialNumber,
            status: 'registered',
            currentOwner: owner,
            ownershipHistory: [
                {
                    owner,
                    timestamp: new Date().toISOString(),
                    location
                }
            ],
            metadata: {
                weight,
                materials,
                registrationDate: new Date().toISOString()
            },
            docType: 'device'
        };

        await ctx.stub.putState(deviceId, Buffer.from(JSON.stringify(device)));
        console.info('============= END : Register Device ===========');
        return JSON.stringify(device);
    }

    async queryDevice(ctx, deviceId) {
        const deviceAsBytes = await ctx.stub.getState(deviceId);
        if (!deviceAsBytes || deviceAsBytes.length === 0) {
            throw new Error(`Device ${deviceId} does not exist`);
        }
        console.log(deviceAsBytes.toString());
        return deviceAsBytes.toString();
    }

    async queryAllDevices(ctx) {
        const startKey = '';
        const endKey = '';
        const allResults = [];
        
        const iterator = await ctx.stub.getStateByRange(startKey, endKey);
        let result = await iterator.next();
        
        while (!result.done) {
            const strValue = Buffer.from(result.value.value.toString()).toString('utf8');
            let record;
            try {
                record = JSON.parse(strValue);
            } catch (err) {
                console.log(err);
                record = strValue;
            }
            allResults.push({ Key: result.value.key, Record: record });
            result = await iterator.next();
        }
        
        await iterator.close();
        return JSON.stringify(allResults);
    }

    async transferDevice(ctx, deviceId, newOwner, location) {
        console.info('============= START : Transfer Device ===========');

        const deviceAsBytes = await ctx.stub.getState(deviceId);
        if (!deviceAsBytes || deviceAsBytes.length === 0) {
            throw new Error(`Device ${deviceId} does not exist`);
        }
        
        const device = JSON.parse(deviceAsBytes.toString());
        
        const transferRecord = {
            owner: newOwner,
            timestamp: new Date().toISOString(),
            location
        };
        
        device.ownershipHistory.push(transferRecord);
        device.currentOwner = newOwner;

        await ctx.stub.putState(deviceId, Buffer.from(JSON.stringify(device)));
        console.info('============= END : Transfer Device ===========');
        return JSON.stringify(device);
    }

    async updateDeviceStatus(ctx, deviceId, status) {
        console.info('============= START : Update Device Status ===========');

        const deviceAsBytes = await ctx.stub.getState(deviceId);
        if (!deviceAsBytes || deviceAsBytes.length === 0) {
            throw new Error(`Device ${deviceId} does not exist`);
        }
        
        const device = JSON.parse(deviceAsBytes.toString());
        device.status = status;

        await ctx.stub.putState(deviceId, Buffer.from(JSON.stringify(device)));
        console.info('============= END : Update Device Status ===========');
        return JSON.stringify(device);
    }

    async getDeviceHistory(ctx, deviceId) {
        console.info('============= START : Get Device History ===========');

        const iterator = await ctx.stub.getHistoryForKey(deviceId);
        const allResults = [];
        let result = await iterator.next();
        
        while (!result.done) {
            const strValue = Buffer.from(result.value.value.toString()).toString('utf8');
            let record;
            try {
                record = JSON.parse(strValue);
            } catch (err) {
                console.log(err);
                record = strValue;
            }
            
            allResults.push({
                TxId: result.value.txId,
                Timestamp: result.value.timestamp,
                IsDelete: result.value.is_delete ? result.value.is_delete.toString() : 'false',
                Value: record
            });
            
            result = await iterator.next();
        }
        
        await iterator.close();
        console.info('============= END : Get Device History ===========');
        return JSON.stringify(allResults);
    }

    async deleteDevice(ctx, deviceId) {
        console.info('============= START : Delete Device ===========');

        const exists = await this.deviceExists(ctx, deviceId);
        if (!exists) {
            throw new Error(`Device ${deviceId} does not exist`);
        }

        await ctx.stub.deleteState(deviceId);
        console.info('============= END : Delete Device ===========');
    }

    async deviceExists(ctx, deviceId) {
        const deviceAsBytes = await ctx.stub.getState(deviceId);
        return deviceAsBytes && deviceAsBytes.length > 0;
    }

}

module.exports = EWasteContract;
