%% ============================================================
% MINI-PROJET : CLASSIFICATION DE PARASITES SANGUINS
% LIVRABLE 2 : SOUS-ECHANTILLONNAGE + 4 EXPERIENCES
%
% NouveauImages : 843 images par classe (tirage aleatoire, rng(42))
% Fusion finale : anciennes images + nouvelles images equilibrees
%
% Augmentation : 4 orientations (0, 90, 180, 270 degres)
% SVM : noyau polynomial, ordre 3, ECOC one-vs-one
%
% E1 : Scattering + SVM sur images augmentees
% E2 : PCA 95 % + SVM sur images augmentees
% E3 : Scattering + HSV + SVM sur images augmentees
% E4 : PCA 95 % + HSV + SVM sur images augmentees
%
% Seules les 4 matrices de confusion et le tableau final sont affiches.
% Les fichiers excedentaires de NouveauImages ne sont PAS supprimes.
%% ============================================================


%% ============================================================
% INSTRUCTIONS D'EXECUTION POUR L'ENSEIGNANTE
%
% DEPOT GITHUB :
% https://github.com/AhmedYassineSablaoui/Classification-Parasites-Sanguins
%
% 1. Telecharger ce fichier MATLAB et l'archive
%    Projet_Parasites_Code_Pret_GitHub.zip depuis la page du depot.
%
% 2. Extraire l'archive ZIP. Elle doit contenir les dossiers :
%       BloodSmearImages
%       NouveauImages
%
% 3. Placer les deux dossiers de donnees a cote de ce fichier .m,
%    ou conserver le dossier extrait Projet_Parasites_Code_Pret_GitHub
%    a cote de ce fichier. Le programme cherche ces emplacements.
%
% 4. Ouvrir ce fichier dans MATLAB et cliquer sur RUN.
%
% 5. Si un dataset n'est pas trouve automatiquement, une fenetre
%    permet de selectionner manuellement son dossier.
%
% IMPORTANT :
% - Aucun fichier image original n'est supprime ou deplace.
% - Le sous-echantillonnage se fait uniquement dans l'ImageDatastore.
% - Les toolboxes MATLAB requises sont Wavelet, Image Processing,
%   et Statistics and Machine Learning.
%
% PARAMETRES :
% - Sous-echantillonnage : 843 images par classe dans NouveauImages.
% - Graine aleatoire : rng(42).
% - Separation : 70 % entrainement / 30 % test.
% - Augmentation : 0, 90, 180 et 270 degres, entrainement seulement.
%
% EXPERIENCES :
% E1 : Scattering + SVM.
% E2 : PCA 95 % + SVM.
% E3 : Scattering + HSV + SVM.
% E4 : PCA 95 % + HSV + SVM.
%% ============================================================
clc;
clear;
close all;

%% 1. CHEMINS ET PARAMETRES

scriptPath = mfilename('fullpath');
if isempty(scriptPath)
    % Si le script est lance depuis la Command Window, utiliser le dossier courant.
    projectFolder = pwd;
else
    % Le dossier du projet est celui qui contient ce fichier .m.
    projectFolder = fileparts(scriptPath);
end

% Chercher les datasets dans des emplacements relatifs au projet.
% Organisation recommandee :
% PROJET/ livrable2Finale_portable.m
%        / BloodSmearImages/...
%        / NouveauImages/...
% Une organisation PROJET/data/<nom_dataset>/ est aussi acceptee.
ancienFolder = trouverDossierDataset(projectFolder, 'BloodSmearImages');
nouveauFolder = trouverDossierDataset(projectFolder, 'NouveauImages');

fprintf('Dossier du projet : %s\n', projectFolder);
fprintf('Dataset ancien : %s\n', ancienFolder);
fprintf('Dataset nouveau : %s\n', nouveauFolder);

ordreClasses = {'Babesiosis', 'Plasmodium-gametocyte', 'Trypanosomiasis'};
nouvellesImagesParClasse = 843;
tailleImage = [300 300];
nombreBinsHSV = 16;
variancePCA = 95;

%% 2. CHARGER LES DEUX DATASETS

imdsAncien = imageDatastore(ancienFolder, ...
    'IncludeSubfolders', true, 'LabelSource', 'foldernames');

imdsNouveauBrut = imageDatastore(nouveauFolder, ...
    'IncludeSubfolders', true, 'LabelSource', 'foldernames');

labelsAnciennes = normaliserLabels(imdsAncien.Labels);
labelsNouvellesBrutes = normaliserLabels(imdsNouveauBrut.Labels);

fprintf('\nAnciennes images : %d\n', numel(imdsAncien.Files));
fprintf('Nouvelles images avant sous-echantillonnage : %d\n', ...
    numel(imdsNouveauBrut.Files));

%% 3. SOUS-ECHANTILLONNER NOUVEAUIMAGES A 843 IMAGES PAR CLASSE

% Ce tirage agit seulement sur la liste des fichiers du datastore.
% Aucun fichier du disque dur n'est supprime, deplace ou modifie.
rng(42, 'twister');

fichiersNouveaux = string(imdsNouveauBrut.Files(:));
fichiersNouveauxSelectionnes = strings(0, 1);
labelsNouvellesSelectionnees = strings(0, 1);
fichiersNouveauxExclus = strings(0, 1);

fprintf('\nSous-echantillonnage de NouveauImages :\n');

for c = 1:numel(ordreClasses)

    classe = ordreClasses{c};
    indicesClasse = find(strcmp(labelsNouvellesBrutes, classe));
    nombreDisponible = numel(indicesClasse);

    if nombreDisponible < nouvellesImagesParClasse
        error(['La classe %s ne contient que %d images. ' ...
            'Il en faut au moins %d.'], ...
            classe, nombreDisponible, nouvellesImagesParClasse);
    end

    % Garder toutes les images si le nombre est deja egal a 843.
    % Sinon, choisir aleatoirement 843 fichiers.
    ordreAleatoire = randperm(nombreDisponible);
    indicesGardes = indicesClasse(ordreAleatoire(1:nouvellesImagesParClasse));
    indicesExclus = indicesClasse(ordreAleatoire(nouvellesImagesParClasse+1:end));

    fichiersNouveauxSelectionnes = [ ...
        fichiersNouveauxSelectionnes; fichiersNouveaux(indicesGardes)];
    labelsNouvellesSelectionnees = [ ...
        labelsNouvellesSelectionnees; repmat(string(classe), nouvellesImagesParClasse, 1)];
    fichiersNouveauxExclus = [ ...
        fichiersNouveauxExclus; fichiersNouveaux(indicesExclus)];

    fprintf('  %-25s : %d sur %d conserves, %d exclus du datastore\n', ...
        classe, nouvellesImagesParClasse, nombreDisponible, numel(indicesExclus));
end

% Construire un datastore contenant uniquement les 843 fichiers retenus
imdsNouveau = imageDatastore(cellstr(fichiersNouveauxSelectionnes));
imdsNouveau.Labels = categorical(cellstr(labelsNouvellesSelectionnees), ordreClasses);

% Enregistrer les listes retenues/exclues pour assurer la tracabilite.
% Les fichiers exclus restent physiquement dans NouveauImages.
save(fullfile(projectFolder, 'selection_NouveauImages_843.mat'), ...
    'fichiersNouveauxSelectionnes', 'fichiersNouveauxExclus');

%% 4. FUSIONNER LES ANCIENNES IMAGES ET LES NOUVELLES IMAGES EQUILIBREES

fichiersAnciens = string(imdsAncien.Files(:));
labelsAnciennes = string(labelsAnciennes(:));

fichiersFusionnes = [fichiersAnciens; fichiersNouveauxSelectionnes];
labelsFusionnes = [labelsAnciennes; labelsNouvellesSelectionnees];

imds = imageDatastore(cellstr(fichiersFusionnes));
imds.Labels = categorical(cellstr(labelsFusionnes), ordreClasses);

comptageFinal = countEachLabel(imds);
fprintf('\nDataset final apres fusion : %d images\n', numel(imds.Files));
for c = 1:numel(ordreClasses)
    fprintf('  %-25s : %d images\n', ...
        ordreClasses{c}, comptageFinal.Count(c));
end

if any(comptageFinal.Count ~= comptageFinal.Count(1))
    warning('Le dataset fusionne n''est pas parfaitement equilibre.');
end

%% 5. SEPARATION REPRODUCTIBLE 70/30

% Reinitialiser rng(42) pour que le split soit independant du tirage
% des 843 nouvelles images et reproductible a chaque execution.
rng(42, 'twister');
[imdsTrain, imdsTest] = splitEachLabel(imds, 0.70, 'randomized');

YTrain = imdsTrain.Labels;
YTest = imdsTest.Labels;

fprintf('\nEntrainement : %d images ; test : %d images\n', ...
    numel(YTrain), numel(YTest));

fichiersTrain = string(imdsTrain.Files(:));
fichiersTest = string(imdsTest.Files(:));
save(fullfile(projectFolder, 'separation_livrable2.mat'), ...
    'fichiersTrain', 'fichiersTest', 'YTrain', 'YTest');

%% 6. CREER LE RESEAU WAVELET SCATTERING

sf = waveletScattering2( ...
    'ImageSize', tailleImage, ...
    'InvarianceScale', 40, ...
    'QualityFactors', [2 1], ...
    'NumRotations', [2 2]);

fprintf('\nReseau Wavelet Scattering cree.\n');

%% 7. EXTRAIRE LES DONNEES D'ENTRAINEMENT AUGMENTEES ET DE TEST

% Pour chaque image d'entrainement :
% - calculer Scattering sur les 4 orientations ;
% - calculer HSV une seule fois, puis reutiliser son histogramme ;
% - conserver les pixels gris des 4 orientations pour la PCA.
% Pour le test : utiliser uniquement les images originales.

[FScatTrainAug, FHSVTrainAug, XPixelsTrainAug, YTrainAug, ...
    tempsScatteringTrain, tempsHSVTrain, tempsPixelsTrain, tempsPrepTrain] = ...
    extraireTrainAugmente(sf, imdsTrain, tailleImage, nombreBinsHSV);

[FScatTest, FHSVTest, XPixelsTest, ...
    tempsScatteringTest, tempsHSVTest, tempsPixelsTest, tempsPrepTest] = ...
    extraireTest(sf, imdsTest, tailleImage, nombreBinsHSV);

fprintf('\nDonnees preparees :\n');
fprintf('  Images d''entrainement apres augmentation : %d\n', numel(YTrainAug));
fprintf('  Images de test non augmentees : %d\n', numel(YTest));
fprintf('  Scattering : %d caracteristiques\n', size(FScatTrainAug, 2));
fprintf('  HSV : %d caracteristiques\n', size(FHSVTrainAug, 2));
fprintf('  Pixels PCA : %d par image\n', size(XPixelsTrainAug, 2));

% Temps des extractions partagees entre les experiences
% (les memes caracteristiques sont reutilisees quand c'est possible).
tempsScattering = tempsScatteringTrain + tempsScatteringTest;
tempsHSV = tempsHSVTrain + tempsHSVTest;
tempsPreparationPixels = tempsPixelsTrain + tempsPixelsTest;
tempsLecturePreparation = tempsPrepTrain + tempsPrepTest;

%% 8. E1 : SCATTERING + SVM SUR IMAGES AUGMENTEES

tic;
modeleE1 = entrainerSVM(FScatTrainAug, YTrainAug, true);
tempsTrainE1 = toc;

tic;
YPredE1 = predict(modeleE1, FScatTest);
tempsPredictionE1 = toc;

R1 = evaluerModele(YTest, YPredE1, ordreClasses, ...
    'E1 - Scattering + SVM (augmentation)');

%% 9. PCA 95 % : AJUSTEMENT SUR L'ENTRAINEMENT AUGMENTE UNIQUEMENT

% PCA duale : mathematiquement equivalente a la PCA classique,
% mais evite de creer une enorme matrice coeff (90000 x nombreComposantes).
% mu, les vecteurs propres et les valeurs propres sont calcules uniquement
% a partir des pixels gris des images d'entrainement augmentees.

[scoresPCATrainBruts, scoresPCATestBruts, modelePCA, tempsPCA] = ...
    ajusterPCAEtProjeter(XPixelsTrainAug, XPixelsTest, variancePCA);

% Les matrices de pixels ne sont plus necessaires apres la projection PCA.
clear XPixelsTrainAug XPixelsTest;

% Les scores PCA peuvent etre stockes en simple precision pour economiser
% la memoire pendant l'entrainement des SVM.
scoresPCATrainBruts = single(scoresPCATrainBruts);
scoresPCATestBruts = single(scoresPCATestBruts);

fprintf('\nPCA : %d composantes retenues pour %.1f %% de variance.\n', ...
    modelePCA.nombreComposantes, variancePCA);

% Standardisation des scores PCA : statistiques apprises sur le train augmente.
tic;
[ scoresPCATrain, scoresPCATest, statsPCA ] = ...
    standardiserTrainTest(scoresPCATrainBruts, scoresPCATestBruts);
tempsStandardisationPCA = toc;

%% 10. E2 : PCA 95 % + SVM SUR IMAGES AUGMENTEES

tic;
modeleE2 = entrainerSVM(scoresPCATrain, YTrainAug, false);
tempsTrainE2 = toc;

tic;
YPredE2 = predict(modeleE2, scoresPCATest);
tempsPredictionE2 = toc;

R2 = evaluerModele(YTest, YPredE2, ordreClasses, ...
    'E2 - PCA 95% + SVM (augmentation)');

%% 11. E3 : SCATTERING + HSV + SVM SUR IMAGES AUGMENTEES

% Standardiser chaque bloc uniquement avec les images augmentees du train.
% Les memes moyennes/ecarts-types sont ensuite appliques au test original.
tic;
[FTrainE3, FTestE3, statsE3] = fusionnerBlocs( ...
    FScatTrainAug, FHSVTrainAug, FScatTest, FHSVTest);
tempsStandardisationE3 = toc;

tic;
modeleE3 = entrainerSVM(FTrainE3, YTrainAug, false);
tempsTrainE3 = toc;

tic;
YPredE3 = predict(modeleE3, FTestE3);
tempsPredictionE3 = toc;

R3 = evaluerModele(YTest, YPredE3, ordreClasses, ...
    'E3 - Scattering + HSV + SVM (augmentation)');

%% 12. E4 : PCA 95 % + HSV + SVM SUR IMAGES AUGMENTEES

% Le bloc PCA est celui ajuste sur les pixels gris augmentes du train.
% Le bloc HSV est reutilise : une rotation ne change pas son histogramme global.
% Chaque bloc est standardise sur le train augmente, puis pondere par sqrt(d).
tic;
[FTrainE4, FTestE4, statsE4] = fusionnerBlocs( ...
    scoresPCATrainBruts, FHSVTrainAug, scoresPCATestBruts, FHSVTest);
tempsStandardisationE4 = toc;

tic;
modeleE4 = entrainerSVM(FTrainE4, YTrainAug, false);
tempsTrainE4 = toc;

tic;
YPredE4 = predict(modeleE4, FTestE4);
tempsPredictionE4 = toc;

R4 = evaluerModele(YTest, YPredE4, ordreClasses, ...
    'E4 - PCA 95% + HSV + SVM (augmentation)');

%% 13. AFFICHER UNIQUEMENT LES QUATRE MATRICES DE CONFUSION

% Aucun autre graphique n'est cree dans ce script.
afficherMatrice(R1.confusion, ordreClasses, ...
    'E1 - Scattering + SVM (augmentation)');
afficherMatrice(R2.confusion, ordreClasses, ...
    'E2 - PCA 95% + SVM (augmentation)');
afficherMatrice(R3.confusion, ordreClasses, ...
    'E3 - Scattering + HSV + SVM (augmentation)');
afficherMatrice(R4.confusion, ordreClasses, ...
    'E4 - PCA 95% + HSV + SVM (augmentation)');

%% 14. UN SEUL TABLEAU FINAL DE COMPARAISON

nomsExperiences = { ...
    'E1 - Scattering + SVM'; ...
    'E2 - PCA 95% + SVM'; ...
    'E3 - Scattering + HSV + SVM'; ...
    'E4 - PCA 95% + HSV + SVM'};

accuracy = [R1.accuracy; R2.accuracy; R3.accuracy; R4.accuracy];
%% METRIQUES MOYENNES DES QUATRE EXPERIENCES

% Precision macro
precisionMacro = [
    R1.macroPrecision;
    R2.macroPrecision;
    R3.macroPrecision;
    R4.macroPrecision
];

% Rappel macro
rappelMacro = [
    R1.macroRecall;
    R2.macroRecall;
    R3.macroRecall;
    R4.macroRecall
];

% F1-score macro
f1Macro = [
    R1.macroF1;
    R2.macroF1;
    R3.macroF1;
    R4.macroF1
];

% Temps d'extraction/preparation propres a chaque pipeline.
tempsFeatures = [ ...
    tempsLecturePreparation + tempsScattering; ...
    tempsLecturePreparation + tempsPreparationPixels + tempsPCA + tempsStandardisationPCA; ...
    tempsLecturePreparation + tempsScattering + tempsHSV + tempsStandardisationE3; ...
    tempsLecturePreparation + tempsPreparationPixels + tempsPCA + tempsHSV + tempsStandardisationE4];

tempsEntrainement = [tempsTrainE1; tempsTrainE2; tempsTrainE3; tempsTrainE4];
tempsPrediction = [tempsPredictionE1; tempsPredictionE2; ...
    tempsPredictionE3; tempsPredictionE4];
tempsTotal = tempsFeatures + tempsEntrainement + tempsPrediction;

comparaisonFinale = table(nomsExperiences, accuracy, precisionMacro, ...
    rappelMacro, f1Macro, tempsFeatures, tempsEntrainement, ...
    tempsPrediction, tempsTotal, ...
    'VariableNames', {'Experience', 'Accuracy_pct', 'MacroPrecision', ...
    'MacroRecall', 'MacroF1', 'FeaturePreparation_s', ...
    'Training_s', 'Prediction_s', 'Total_s'});

fprintf('\n================ COMPARAISON FINALE ================\n');
disp(comparaisonFinale);

%% 15. SAUVEGARDER LES RESULTATS

save(fullfile(projectFolder, 'resultats_livrable2_4experiences.mat'), ...
    'comparaisonFinale', 'R1', 'R2', 'R3', 'R4', ...
    'YTest', 'YTrainAug', 'YPredE1', 'YPredE2', 'YPredE3', 'YPredE4', ...
    'modeleE1', 'modeleE2', 'modeleE3', 'modeleE4', ...
    'modelePCA', 'statsPCA', 'statsE3', 'statsE4', ...
    'fichiersNouveauxSelectionnes', 'fichiersNouveauxExclus', ...
    'fichiersTrain', 'fichiersTest');

fprintf('\nResultats sauvegardes dans resultats_livrable2_4experiences.mat\n');
fprintf('Aucun fichier image de NouveauImages n''a ete supprime ou deplace.\n');
fprintf('LIVRABLE 2 TERMINE.\n');

%% ============================================================
% FONCTIONS LOCALES
%% ============================================================

function dossier = trouverDossierDataset(projectFolder, nomDataset)
    % Recherche automatique dans les emplacements habituels.
    emplacements = { ...
        fullfile(projectFolder, nomDataset), ...
        fullfile(projectFolder, 'Projet_Parasites_Code_Pret_GitHub', nomDataset), ...
        fullfile(projectFolder, 'data', nomDataset), ...
        fullfile(projectFolder, 'datasets', nomDataset)};

    dossier = '';
    for i = 1:numel(emplacements)
        if isfolder(emplacements{i})
            dossier = emplacements{i};
            return;
        end
    end

    % Si le dataset n'est pas a l'emplacement attendu, demander a
    % l'utilisateur de selectionner son dossier (ex. dossier OneDrive).
    fprintf('\nLe dossier %s n''a pas ete trouve automatiquement.\n', nomDataset);
    dossierChoisi = uigetdir(projectFolder, ...
        ['Selectionnez le dossier ' nomDataset]);

    if isequal(dossierChoisi, 0)
        error(['Dossier %s introuvable. Placez-le a cote du script, dans ' ...
            'Projet_Parasites_Code_Pret_GitHub/, data/ ou datasets/, ' ...
            'ou selectionnez-le au lancement.'], nomDataset);
    end

    dossier = dossierChoisi;
end


function labels = normaliserLabels(labelsOriginal)
    noms = cellstr(string(labelsOriginal));
    labels = cell(size(noms));

    for k = 1:numel(noms)
        nom = lower(strtrim(noms{k}));
        switch nom
            case {'babesia', 'babesiosis'}
                labels{k} = 'Babesiosis';
            case {'plasmodium', 'plasmodium-gametocyte'}
                labels{k} = 'Plasmodium-gametocyte';
            case {'trypanosome', 'trypanosomiasis'}
                labels{k} = 'Trypanosomiasis';
            otherwise
                error('Classe inconnue : %s', noms{k});
        end
    end
end

function [Irgb, Igray] = preparerImage(imdsLocal, indice, tailleImage)
    I = readimage(imdsLocal, indice);

    if size(I, 3) == 4
        I = I(:, :, 1:3);
    elseif size(I, 3) == 1
        I = repmat(I, [1 1 3]);
    end

    I = im2single(I);
    Irgb = imresize(I, tailleImage);
    Igray = rgb2gray(Irgb);
end

function h = calculerHSV(Irgb, nombreBins)
    imageHSV = rgb2hsv(Irgb);
    limites = linspace(0, 1, nombreBins + 1);

    H = imageHSV(:, :, 1);
    S = imageHSV(:, :, 2);
    V = imageHSV(:, :, 3);

    histH = histcounts(H(:), limites);
    histS = histcounts(S(:), limites);
    histV = histcounts(V(:), limites);

    histH = histH / numel(H);
    histS = histS / numel(S);
    histV = histV / numel(V);

    h = single([histH histS histV]);
end

function [FScat, FHSV, XPixels, YAug, tScat, tHSV, tPixels, tPrep] = ...
    extraireTrainAugmente(sf, imdsTrain, tailleImage, nombreBins)

    n = numel(imdsTrain.Files);
    nAug = 4 * n;
    dimensionsPixels = prod(tailleImage);

    FScat = [];
    FHSV = zeros(nAug, 3 * nombreBins, 'single');
    XPixels = zeros(nAug, dimensionsPixels, 'uint8');
    YAug = repmat(imdsTrain.Labels(1), nAug, 1);

    tScat = 0;
    tHSV = 0;
    tPixels = 0;
    tPrep = 0;

    for k = 1:n
        debut = tic;
        [Irgb, Igray] = preparerImage(imdsTrain, k, tailleImage);
        tPrep = tPrep + toc(debut);
        lignes = (k - 1) * 4 + (1:4);

        % Histogramme HSV calcule une seule fois par image originale.
        debut = tic;
        hsvOriginal = calculerHSV(Irgb, nombreBins);
        tHSV = tHSV + toc(debut);
        FHSV(lignes, :) = repmat(hsvOriginal, 4, 1);

        YAug(lignes) = imdsTrain.Labels(k);

        for rotation = 0:3
            ligne = lignes(rotation + 1);
            imageTournee = rot90(Igray, rotation);

            % Pixels gris en uint8 pour limiter l'utilisation de memoire.
            debut = tic;
            XPixels(ligne, :) = uint8(round(255 * imageTournee(:)'));
            tPixels = tPixels + toc(debut);

            % Scattering pour chacune des quatre orientations.
            debut = tic;
            coefficients = featureMatrix(sf, imageTournee);
            vecteur = double(mean(coefficients, 2));
            tScat = tScat + toc(debut);

            if isempty(FScat)
                FScat = zeros(nAug, numel(vecteur), 'single');
            end
            FScat(ligne, :) = single(vecteur(:)');
        end
    end
end

function [FScat, FHSV, XPixels, tScat, tHSV, tPixels, tPrep] = ...
    extraireTest(sf, imdsTest, tailleImage, nombreBins)

    n = numel(imdsTest.Files);
    dimensionsPixels = prod(tailleImage);

    FScat = [];
    FHSV = zeros(n, 3 * nombreBins, 'single');
    XPixels = zeros(n, dimensionsPixels, 'uint8');

    tScat = 0;
    tHSV = 0;
    tPixels = 0;
    tPrep = 0;

    for k = 1:n
        debut = tic;
        [Irgb, Igray] = preparerImage(imdsTest, k, tailleImage);
        tPrep = tPrep + toc(debut);

        debut = tic;
        coefficients = featureMatrix(sf, Igray);
        vecteur = double(mean(coefficients, 2));
        tScat = tScat + toc(debut);

        if isempty(FScat)
            FScat = zeros(n, numel(vecteur), 'single');
        end
        FScat(k, :) = single(vecteur(:)');

        debut = tic;
        FHSV(k, :) = calculerHSV(Irgb, nombreBins);
        tHSV = tHSV + toc(debut);

        debut = tic;
        XPixels(k, :) = uint8(round(255 * Igray(:)'));
        tPixels = tPixels + toc(debut);
    end
end

function [scoresTrain, scoresTest, modele, temps] = ...
    ajusterPCAEtProjeter(XTrainPixels, XTestPixels, varianceVoulue)

    % PCA duale sur les observations d'entrainement augmentees.
    % La matrice coeff classique est representee implicitement par :
    % coeff = XTrainCentre' * V / sqrt(lambda).
    % Cette representation evite de stocker une matrice 90000 x K enorme.

    debutTotal = tic;
    [nTrain, nPixels] = size(XTrainPixels);
    nTest = size(XTestPixels, 1);
    tailleBloc = 1024;

    % Moyenne par pixel, calculee uniquement sur le train augmente.
    mu = zeros(1, nPixels, 'double');
    for debut = 1:tailleBloc:nPixels
        colonnes = debut:min(debut + tailleBloc - 1, nPixels);
        bloc = double(XTrainPixels(:, colonnes));
        mu(colonnes) = mean(bloc, 1);
    end

    % Matrice de Gram : Xcentre * Xcentre'.
    % Les pixels sont traites par blocs pour limiter la memoire.
    gram = zeros(nTrain, nTrain, 'double');
    for debut = 1:tailleBloc:nPixels
        colonnes = debut:min(debut + tailleBloc - 1, nPixels);
        bloc = double(XTrainPixels(:, colonnes));
        bloc = bsxfun(@minus, bloc, mu(colonnes));
        gram = gram + bloc * bloc';
    end
    gram = (gram + gram') / 2;

    % Decomposition spectrale de la matrice de Gram.
    [vecteursPropres, valeursPropres] = eig(gram, 'vector');
    valeursPropres(valeursPropres < 0) = 0;
    [valeursPropres, ordre] = sort(valeursPropres, 'descend');
    vecteursPropres = vecteursPropres(:, ordre);

    varianceTotale = sum(valeursPropres);
    if varianceTotale <= 0
        error('La variance des pixels d''entrainement est nulle.');
    end

    nombreComposantes = find( ...
        cumsum(valeursPropres) / varianceTotale >= varianceVoulue / 100, ...
        1, 'first');

    lambda = valeursPropres(1:nombreComposantes);
    V = vecteursPropres(:, 1:nombreComposantes);

    % Scores PCA des observations d'entrainement.
    scoresTrain = bsxfun(@times, V, sqrt(lambda)');

    % Projection du test avec la meme moyenne et la meme base PCA.
    % cross = XTrainCentre * XTestCentre'.
    cross = zeros(nTrain, nTest, 'double');
    for debut = 1:tailleBloc:nPixels
        colonnes = debut:min(debut + tailleBloc - 1, nPixels);

        blocTrain = double(XTrainPixels(:, colonnes));
        blocTest = double(XTestPixels(:, colonnes));

        blocTrain = bsxfun(@minus, blocTrain, mu(colonnes));
        blocTest = bsxfun(@minus, blocTest, mu(colonnes));

        cross = cross + blocTrain * blocTest';
    end

    scoresTest = bsxfun(@rdivide, cross' * V, sqrt(lambda)');

    % Conserver la representation exacte de la projection PCA.
    modele.mu = mu;
    modele.V = V;
    modele.lambda = lambda;
    modele.coeffDual = bsxfun(@rdivide, V, sqrt(lambda)');
    modele.nombreComposantes = nombreComposantes;
    modele.varianceConservee = ...
        100 * sum(lambda) / varianceTotale;
    modele.descriptionCoeff = ...
        'coeff = XTrainCentre'' * V * diag(1./sqrt(lambda))';

    temps = toc(debutTotal);
end

function [XTrainStd, XTestStd, stats] = ...
    standardiserTrainTest(XTrain, XTest)

    % Tous les parametres sont appris sur le train seulement.
    moyenne = mean(XTrain, 1);
    ecartType = std(XTrain, 0, 1);
    ecartType(ecartType == 0) = 1;

    XTrainStd = bsxfun(@rdivide, bsxfun(@minus, XTrain, moyenne), ecartType);
    XTestStd = bsxfun(@rdivide, bsxfun(@minus, XTest, moyenne), ecartType);

    stats.moyenne = moyenne;
    stats.ecartType = ecartType;
end

function [XTrainFusion, XTestFusion, stats] = fusionnerBlocs( ...
    ATrain, BTrain, ATest, BTest)

    % Standardiser le premier bloc a partir du train augmente.
    [ATrainStd, ATestStd, statsA] = standardiserTrainTest(ATrain, ATest);

    % Standardiser le deuxieme bloc a partir du train augmente.
    [BTrainStd, BTestStd, statsB] = standardiserTrainTest(BTrain, BTest);

    % Ponderation par sqrt(d) pour controler le poids global des blocs.
    dA = size(ATrainStd, 2);
    dB = size(BTrainStd, 2);

    ATrainStd = ATrainStd / sqrt(dA);
    ATestStd = ATestStd / sqrt(dA);
    BTrainStd = BTrainStd / sqrt(dB);
    BTestStd = BTestStd / sqrt(dB);

    XTrainFusion = [ATrainStd BTrainStd];
    XTestFusion = [ATestStd BTestStd];

    stats.blocA = statsA;
    stats.blocB = statsB;
    stats.dimensionA = dA;
    stats.dimensionB = dB;
end

function modele = entrainerSVM(XTrain, YTrain, standardiserInterne)
    modeleSVM = templateSVM( ...
        'KernelFunction', 'polynomial', ...
        'PolynomialOrder', 3, ...
        'Standardize', standardiserInterne);

    modele = fitcecoc(XTrain, YTrain, ...
        'Learners', modeleSVM, ...
        'Coding', 'onevsone');
end

function R = evaluerModele(YTest, YPred, classes, nomModele)
    matrice = confusionmat(YTest, YPred, 'Order', classes);

    TP = diag(matrice);
    FP = sum(matrice, 1)' - TP;
    FN = sum(matrice, 2) - TP;

    nClasses = numel(classes);
    precision = zeros(nClasses, 1);
    rappel = zeros(nClasses, 1);
    f1 = zeros(nClasses, 1);

    for c = 1:nClasses
        if TP(c) + FP(c) > 0
            precision(c) = TP(c) / (TP(c) + FP(c));
        end
        if TP(c) + FN(c) > 0
            rappel(c) = TP(c) / (TP(c) + FN(c));
        end
        if precision(c) + rappel(c) > 0
            f1(c) = 2 * precision(c) * rappel(c) / ...
                (precision(c) + rappel(c));
        end
    end

    R.accuracy = 100 * sum(TP) / sum(matrice(:));
    R.macroPrecision = mean(precision);
    R.macroRecall = mean(rappel);
    R.macroF1 = mean(f1);
    R.confusion = matrice;
    R.precisionParClasse = precision;
    R.rappelParClasse = rappel;
    R.f1ParClasse = f1;
end

function afficherMatrice(matrice, classes, nomModele)
    figure('Name', nomModele, 'Color', 'w');
    chart = confusionchart(matrice, classes);
    chart.Title = nomModele;
end
