/*
 * GB Sphere Area Analysis
 *
 * Description:
 * ImageJ macro for measuring the area of a glioblastoma (GB) sphere
 * from a single-channel GFP fluorescence image.
 *
 * Workflow:
 * 1. Adjust brightness and contrast.
 * 2. Convert image to 8-bit.
 * 3. Set threshold and generate binary mask.
 * 4. Select the GB sphere region of interest (ROI).
 * 5. Measure ROI area.
 * 6. Export the binary mask, ROI, and measurement results.
 *
 * Requirements:
 * - Fiji / ImageJ
 * - Single-channel GFP image
 *
 * Output:
 * - Binary mask (.tif)
 * - ROI (.zip)
 * - Measurement results (.csv)
 *
 * Please cite the associated manuscript if you use this method:
 * [INSERT MANUSCRIPT DOI OR REFERENCE]
 */
 // --------------------------------------------------
// 1. INITIAL SETTINGS
// --------------------------------------------------
// Run on single-channel GFP image of GB sphere

// Get original image name
originalName = getTitle();
resultName = replace(originalName, ".lif", "");

// Define output folder (CHANGE THIS PATH)
OutputFolder = "C:/Users/li430950/Desktop/Patient exp 9 invasion/Day 6/";

// Create output directories
File.makeDirectory(OutputFolder + "ROIs/");
File.makeDirectory(OutputFolder + "Results/");

// Clear previous measurements and ROIs
run("Clear Results");
roiManager("Reset");

// --------------------------------------------------
// 2. IMAGE PREPROCESSING
// --------------------------------------------------

selectImage(originalName);

// Adjust brightness and contrast
run("Brightness/Contrast...");
waitForUser("Adjust brightness/contrast, click apply and then click OK.");

// Convert image to 8-bit
run("8-bit");
convertedName = getTitle();
selectImage(convertedName);

// Set threshold
run("Threshold...");
waitForUser("Set threshold, click apply and then click OK.");

// Convert thresholded image into binary mask
setOption("BlackBackground", true);
run("Convert to Mask");
run("Close-");

// Save binary mask
saveAs("Tiff", OutputFolder + resultName + "_mask.tif");

// --------------------------------------------------
// 3. ROI SELECTION AND MEASUREMENT
// --------------------------------------------------
// Define measurement settings
run("Set Measurements...", "area limit redirect=None decimal=3");

// User selects GB sphere region
waitForUser("Select the GB sphere region, then click OK to measure.");

// Add selected ROI to ROI Manager
roiManager("Add");

// Measure ROI
roiManager("Measure");

// Save ROI
roiManager("Save", OutputFolder + "ROIs/" + resultName + ".zip");

// Save measurement results
selectWindow("Results");
saveAs("Results", OutputFolder + "Results/" + resultName + ".csv");

// --------------------------------------------------
// 4. COMPLETION
// --------------------------------------------------
waitForUser("Analysis complete.");