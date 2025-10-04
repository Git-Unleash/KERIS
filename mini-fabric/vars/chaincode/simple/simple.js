// simple.js
'use strict';

const { Contract } = require('fabric-contract-api');

class SimpleContract extends Contract {
    async initLedger(ctx) {
        console.log('Ledger initialized');
    }

    async setValue(ctx, key, value) {
        await ctx.stub.putState(key, Buffer.from(value));
    }

    async getValue(ctx, key) {
        const value = await ctx.stub.getState(key);
        if (!value || value.length === 0) {
            throw new Error(`No value found for ${key}`);
        }
        return value.toString();
    }
}

module.exports = SimpleContract;
