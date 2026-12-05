/**
 * ClearPath Data Sync Utility
 * Exports client/src/data/{careersData, traitsData, degreesData, resourcesData}.js
 * into mobile/assets/data/*.json so the native Android app shares exact parity
 * with the web catalog (including offline fallback & verified YouTube links).
 */
import fs from 'fs';
import path from 'path';
import { pathToFileURL } from 'url';

const root = process.cwd();
const clientDataDir = path.join(root, 'client', 'src', 'data');
const mobileDataDir = path.join(root, 'mobile', 'assets', 'data');

fs.mkdirSync(mobileDataDir, { recursive: true });

const { careersData } = await import(pathToFileURL(path.join(clientDataDir, 'careersData.js')).href);
const { traitCategories, archetypePresets, allTraits, NEUTRAL_BASELINE_SCORES } = await import(
  pathToFileURL(path.join(clientDataDir, 'traitsData.js')).href
);
const { DEGREE_CATEGORIES } = await import(pathToFileURL(path.join(clientDataDir, 'degreesData.js')).href);
const { resourcesData } = await import(pathToFileURL(path.join(clientDataDir, 'resourcesData.js')).href);

fs.writeFileSync(path.join(mobileDataDir, 'careers.json'), JSON.stringify(careersData, null, 2));
fs.writeFileSync(
  path.join(mobileDataDir, 'traits.json'),
  JSON.stringify({ traitCategories, archetypePresets, allTraits, NEUTRAL_BASELINE_SCORES }, null, 2)
);
fs.writeFileSync(path.join(mobileDataDir, 'degrees.json'), JSON.stringify(DEGREE_CATEGORIES, null, 2));
fs.writeFileSync(path.join(mobileDataDir, 'resources.json'), JSON.stringify(resourcesData, null, 2));

console.log(
  `Synced to mobile/assets/data -> ${careersData.length} careers, ${allTraits.length} traits (${traitCategories.length} sectors), ${DEGREE_CATEGORIES.length} degree groups, ${resourcesData.length} featured resources.`
);
