class MedicineRecommendation {
  final String name;
  final String type;
  final String? genericName;

  const MedicineRecommendation({
    required this.name,
    required this.type,
    this.genericName,
  });
}

class MedicineRecommendationService {
  static const List<MedicineRecommendation> _recommendations = [
    // A
    MedicineRecommendation(name: 'Abacavir', type: 'Tablet', genericName: 'Abacavir'),
    MedicineRecommendation(name: 'Aceclofenac', type: 'Tablet', genericName: 'Aceclofenac'),
    MedicineRecommendation(name: 'Acemiz', type: 'Tablet', genericName: 'Aceclofenac'),
    MedicineRecommendation(name: 'Acetaminophen', type: 'Tablet', genericName: 'Paracetamol'),
    MedicineRecommendation(name: 'Actifed', type: 'Syrup', genericName: 'Triprolidine & Pseudoephedrine'),
    MedicineRecommendation(name: 'Acyclovir', type: 'Tablet', genericName: 'Acyclovir'),
    MedicineRecommendation(name: 'Adapalene', type: 'Gel', genericName: 'Adapalene'),
    MedicineRecommendation(name: 'Adilip', type: 'Tablet', genericName: 'Fenofibrate'),
    MedicineRecommendation(name: 'Advate', type: 'Injection', genericName: 'Factor VIII'),
    MedicineRecommendation(name: 'Advil', type: 'Tablet', genericName: 'Ibuprofen'),
    MedicineRecommendation(name: 'Albendazole', type: 'Tablet', genericName: 'Albendazole'),
    MedicineRecommendation(name: 'Albuterol', type: 'Inhaler', genericName: 'Salbutamol'),
    MedicineRecommendation(name: 'Aldactone', type: 'Tablet', genericName: 'Spironolactone'),
    MedicineRecommendation(name: 'Aleve', type: 'Tablet', genericName: 'Naproxen'),
    MedicineRecommendation(name: 'Alex Syrup', type: 'Syrup', genericName: 'Dextromethorphan'),
    MedicineRecommendation(name: 'Alka-Seltzer', type: 'Tablet', genericName: 'Aspirin & Sodium Bicarbonate'),
    MedicineRecommendation(name: 'Allegra', type: 'Tablet', genericName: 'Fexofenadine'),
    MedicineRecommendation(name: 'Allopurinol', type: 'Tablet', genericName: 'Allopurinol'),
    MedicineRecommendation(name: 'Alphamox', type: 'Capsule', genericName: 'Amoxicillin'),
    MedicineRecommendation(name: 'Alprazolam', type: 'Tablet', genericName: 'Alprazolam'),
    MedicineRecommendation(name: 'Alprax', type: 'Tablet', genericName: 'Alprazolam'),
    MedicineRecommendation(name: 'Althrocin', type: 'Tablet', genericName: 'Erythromycin'),
    MedicineRecommendation(name: 'Altace', type: 'Tablet', genericName: 'Ramipril'),
    MedicineRecommendation(name: 'Amaryl', type: 'Tablet', genericName: 'Glimepiride'),
    MedicineRecommendation(name: 'Ambiance', type: 'Tablet', genericName: 'Zolpidem'),
    MedicineRecommendation(name: 'Amisulpride', type: 'Tablet', genericName: 'Amisulpride'),
    MedicineRecommendation(name: 'Amitriptyline', type: 'Tablet', genericName: 'Amitriptyline'),
    MedicineRecommendation(name: 'Amlodipine', type: 'Tablet', genericName: 'Amlodipine'),
    MedicineRecommendation(name: 'Amlokind', type: 'Tablet', genericName: 'Amlodipine'),
    MedicineRecommendation(name: 'Amlopres', type: 'Tablet', genericName: 'Amlodipine'),
    MedicineRecommendation(name: 'Amoxicillin', type: 'Capsule', genericName: 'Amoxicillin'),
    MedicineRecommendation(name: 'Amoxil', type: 'Capsule', genericName: 'Amoxicillin'),
    MedicineRecommendation(name: 'Anacin', type: 'Tablet', genericName: 'Aspirin & Caffeine'),
    MedicineRecommendation(name: 'Anastrozole', type: 'Tablet', genericName: 'Anastrozole'),
    MedicineRecommendation(name: 'Angispan', type: 'Capsule', genericName: 'Nitroglycerin'),
    MedicineRecommendation(name: 'Apixaban', type: 'Tablet', genericName: 'Apixaban'),
    MedicineRecommendation(name: 'Arava', type: 'Tablet', genericName: 'Leflunomide'),
    MedicineRecommendation(name: 'Arkamin', type: 'Tablet', genericName: 'Clonidine'),
    MedicineRecommendation(name: 'Ascoril', type: 'Syrup', genericName: 'Bromhexine & Guaiacol'),
    MedicineRecommendation(name: 'Aspirin', type: 'Tablet', genericName: 'Acetylsalicylic Acid'),
    MedicineRecommendation(name: 'Asthalin', type: 'Inhaler', genericName: 'Salbutamol'),
    MedicineRecommendation(name: 'Atarax', type: 'Tablet', genericName: 'Hydroxyzine'),
    MedicineRecommendation(name: 'Atenolol', type: 'Tablet', genericName: 'Atenolol'),
    MedicineRecommendation(name: 'Atorva', type: 'Tablet', genericName: 'Atorvastatin'),
    MedicineRecommendation(name: 'Atorvastatin', type: 'Tablet', genericName: 'Atorvastatin'),
    MedicineRecommendation(name: 'Atrovent', type: 'Inhaler', genericName: 'Ipratropium Bromide'),
    MedicineRecommendation(name: 'Augmentin', type: 'Tablet', genericName: 'Amoxicillin & Clavulanate'),
    MedicineRecommendation(name: 'Avil', type: 'Tablet', genericName: 'Pheniramine Maleate'),
    MedicineRecommendation(name: 'Azathioprine', type: 'Tablet', genericName: 'Azathioprine'),
    MedicineRecommendation(name: 'Azithral', type: 'Tablet', genericName: 'Azithromycin'),
    MedicineRecommendation(name: 'Azithromycin', type: 'Tablet', genericName: 'Azithromycin'),
    MedicineRecommendation(name: 'Azor', type: 'Tablet', genericName: 'Amlodipine & Olmesartan'),

    // B
    MedicineRecommendation(name: 'Baclofen', type: 'Tablet', genericName: 'Baclofen'),
    MedicineRecommendation(name: 'Bactrim', type: 'Tablet', genericName: 'Sulfamethoxazole & Trimethoprim'),
    MedicineRecommendation(name: 'Bactroban', type: 'Ointment', genericName: 'Mupirocin'),
    MedicineRecommendation(name: 'Bambuterol', type: 'Tablet', genericName: 'Bambuterol'),
    MedicineRecommendation(name: 'Banocide Forte', type: 'Tablet', genericName: 'Diethylcarbamazine'),
    MedicineRecommendation(name: 'Becosules', type: 'Capsule', genericName: 'Vitamin B-Complex & C'),
    MedicineRecommendation(name: 'Benadryl', type: 'Syrup', genericName: 'Diphenhydramine'),
    MedicineRecommendation(name: 'Benicar', type: 'Tablet', genericName: 'Olmesartan Medoxomil'),
    MedicineRecommendation(name: 'Betadine', type: 'Ointment', genericName: 'Povidone-Iodine'),
    MedicineRecommendation(name: 'Betamethasone', type: 'Tablet', genericName: 'Betamethasone'),
    MedicineRecommendation(name: 'Betnesol', type: 'Tablet', genericName: 'Betamethasone'),
    MedicineRecommendation(name: 'Betnovate', type: 'Cream', genericName: 'Betamethasone Valerate'),
    MedicineRecommendation(name: 'Biaxin', type: 'Tablet', genericName: 'Clarithromycin'),
    MedicineRecommendation(name: 'Bifilac', type: 'Capsule', genericName: 'Probiotics'),
    MedicineRecommendation(name: 'Bilastine', type: 'Tablet', genericName: 'Bilastine'),
    MedicineRecommendation(name: 'Bimatoprost', type: 'Drops', genericName: 'Bimatoprost'),
    MedicineRecommendation(name: 'Biotin', type: 'Tablet', genericName: 'Vitamin B7'),
    MedicineRecommendation(name: 'Bisoprolol', type: 'Tablet', genericName: 'Bisoprolol'),
    MedicineRecommendation(name: 'Brufen', type: 'Tablet', genericName: 'Ibuprofen'),
    MedicineRecommendation(name: 'Budesonide', type: 'Inhaler', genericName: 'Budesonide'),
    MedicineRecommendation(name: 'Buscopan', type: 'Tablet', genericName: 'Hyoscine Butylbromide'),
    MedicineRecommendation(name: 'Byetta', type: 'Injection', genericName: 'Exenatide'),

    // C
    MedicineRecommendation(name: 'Cabergoline', type: 'Tablet', genericName: 'Cabergoline'),
    MedicineRecommendation(name: 'Calpol', type: 'Tablet', genericName: 'Paracetamol'),
    MedicineRecommendation(name: 'Calpol 500', type: 'Tablet', genericName: 'Paracetamol'),
    MedicineRecommendation(name: 'Calpol 650', type: 'Tablet', genericName: 'Paracetamol'),
    MedicineRecommendation(name: 'Calcium Sandoz', type: 'Tablet', genericName: 'Calcium & Vitamin D3'),
    MedicineRecommendation(name: 'Calcirol', type: 'Sachet', genericName: 'Cholecalciferol (Vitamin D3)'),
    MedicineRecommendation(name: 'Calmpose', type: 'Tablet', genericName: 'Diazepam'),
    MedicineRecommendation(name: 'Candelong', type: 'Tablet', genericName: 'Candesartan'),
    MedicineRecommendation(name: 'Candesartan', type: 'Tablet', genericName: 'Candesartan'),
    MedicineRecommendation(name: 'Candid Cream', type: 'Cream', genericName: 'Clotrimazole'),
    MedicineRecommendation(name: 'Candid Dusting Powder', type: 'Powder', genericName: 'Clotrimazole'),
    MedicineRecommendation(name: 'Capoten', type: 'Tablet', genericName: 'Captopril'),
    MedicineRecommendation(name: 'Carbamazepine', type: 'Tablet', genericName: 'Carbamazepine'),
    MedicineRecommendation(name: 'Carbimazole', type: 'Tablet', genericName: 'Carbimazole'),
    MedicineRecommendation(name: 'Cardace', type: 'Tablet', genericName: 'Ramipril'),
    MedicineRecommendation(name: 'Carisoprodol', type: 'Tablet', genericName: 'Carisoprodol'),
    MedicineRecommendation(name: 'Cartigen', type: 'Tablet', genericName: 'Glucosamine'),
    MedicineRecommendation(name: 'Carvedilol', type: 'Tablet', genericName: 'Carvedilol'),
    MedicineRecommendation(name: 'Cefadroxil', type: 'Tablet', genericName: 'Cefadroxil'),
    MedicineRecommendation(name: 'Cefazolin', type: 'Injection', genericName: 'Cefazolin'),
    MedicineRecommendation(name: 'Cefixime', type: 'Tablet', genericName: 'Cefixime'),
    MedicineRecommendation(name: 'Cefpodoxime', type: 'Tablet', genericName: 'Cefpodoxime'),
    MedicineRecommendation(name: 'Ceftriaxone', type: 'Injection', genericName: 'Ceftriaxone'),
    MedicineRecommendation(name: 'Celebrex', type: 'Capsule', genericName: 'Celecoxib'),
    MedicineRecommendation(name: 'Celecoxib', type: 'Capsule', genericName: 'Celecoxib'),
    MedicineRecommendation(name: 'Celexa', type: 'Tablet', genericName: 'Citalopram'),
    MedicineRecommendation(name: 'Cellcept', type: 'Tablet', genericName: 'Mycophenolate Mofetil'),
    MedicineRecommendation(name: 'Cetirizine', type: 'Tablet', genericName: 'Cetirizine Hydrochloride'),
    MedicineRecommendation(name: 'Chericof', type: 'Syrup', genericName: 'Dextromethorphan & Chlorpheniramine'),
    MedicineRecommendation(name: 'Chlorthalidone', type: 'Tablet', genericName: 'Chlorthalidone'),
    MedicineRecommendation(name: 'Chymoral Forte', type: 'Tablet', genericName: 'Trypsin & Chymotrypsin'),
    MedicineRecommendation(name: 'Cialis', type: 'Tablet', genericName: 'Tadalafil'),
    MedicineRecommendation(name: 'Cifran', type: 'Tablet', genericName: 'Ciprofloxacin'),
    MedicineRecommendation(name: 'Cilnidipine', type: 'Tablet', genericName: 'Cilnidipine'),
    MedicineRecommendation(name: 'Cinnarizine', type: 'Tablet', genericName: 'Cinnarizine'),
    MedicineRecommendation(name: 'Cipro', type: 'Tablet', genericName: 'Ciprofloxacin'),
    MedicineRecommendation(name: 'Ciprofloxacin', type: 'Tablet', genericName: 'Ciprofloxacin'),
    MedicineRecommendation(name: 'Citalopram', type: 'Tablet', genericName: 'Citalopram'),
    MedicineRecommendation(name: 'Claritin', type: 'Tablet', genericName: 'Loratadine'),
    MedicineRecommendation(name: 'Clarithromycin', type: 'Tablet', genericName: 'Clarithromycin'),
    MedicineRecommendation(name: 'Clavam', type: 'Tablet', genericName: 'Amoxicillin & Clavulanate Potassium'),
    MedicineRecommendation(name: 'Clindamycin', type: 'Capsule', genericName: 'Clindamycin'),
    MedicineRecommendation(name: 'Clobetasol', type: 'Cream', genericName: 'Clobetasol Propionate'),
    MedicineRecommendation(name: 'Clonazepam', type: 'Tablet', genericName: 'Clonazepam'),
    MedicineRecommendation(name: 'Clonidine', type: 'Tablet', genericName: 'Clonidine'),
    MedicineRecommendation(name: 'Clonotril', type: 'Tablet', genericName: 'Clonazepam'),
    MedicineRecommendation(name: 'Clopidogrel', type: 'Tablet', genericName: 'Clopidogrel Bisulfate'),
    MedicineRecommendation(name: 'Clopilet', type: 'Tablet', genericName: 'Clopidogrel'),
    MedicineRecommendation(name: 'Clotrimazole', type: 'Cream', genericName: 'Clotrimazole'),
    MedicineRecommendation(name: 'Cloxacillin', type: 'Capsule', genericName: 'Cloxacillin'),
    MedicineRecommendation(name: 'Cobadex', type: 'Capsule', genericName: 'Multivitamins & Minerals'),
    MedicineRecommendation(name: 'Cozaar', type: 'Tablet', genericName: 'Losartan Potassium'),
    MedicineRecommendation(name: 'Colchicine', type: 'Tablet', genericName: 'Colchicine'),
    MedicineRecommendation(name: 'Combiflam', type: 'Tablet', genericName: 'Ibuprofen & Paracetamol'),
    MedicineRecommendation(name: 'Coreg', type: 'Tablet', genericName: 'Carvedilol'),
    MedicineRecommendation(name: 'Cosopt', type: 'Drops', genericName: 'Dorzolamide & Timolol'),
    MedicineRecommendation(name: 'Cremaffin', type: 'Syrup', genericName: 'Liquid Paraffin & Milk of Magnesia'),
    MedicineRecommendation(name: 'Crestor', type: 'Tablet', genericName: 'Rosuvastatin Calcium'),
    MedicineRecommendation(name: 'Crocin', type: 'Tablet', genericName: 'Paracetamol'),
    MedicineRecommendation(name: 'Crocin Pain Relief', type: 'Tablet', genericName: 'Paracetamol & Caffeine'),
    MedicineRecommendation(name: 'Cymbalta', type: 'Capsule', genericName: 'Duloxetine'),

    // D
    MedicineRecommendation(name: 'Dabigatran', type: 'Capsule', genericName: 'Dabigatran Etexilate'),
    MedicineRecommendation(name: 'Dakar', type: 'Capsule', genericName: 'Lansoprazole'),
    MedicineRecommendation(name: 'Dapagliflozin', type: 'Tablet', genericName: 'Dapagliflozin'),
    MedicineRecommendation(name: 'Dapsone', type: 'Tablet', genericName: 'Dapsone'),
    MedicineRecommendation(name: 'Darunavir', type: 'Tablet', genericName: 'Darunavir'),
    MedicineRecommendation(name: 'Deflazacort', type: 'Tablet', genericName: 'Deflazacort'),
    MedicineRecommendation(name: 'Depakote', type: 'Tablet', genericName: 'Divalproex Sodium'),
    MedicineRecommendation(name: 'Desloratadine', type: 'Tablet', genericName: 'Desloratadine'),
    MedicineRecommendation(name: 'Desmopressin', type: 'Tablet', genericName: 'Desmopressin'),
    MedicineRecommendation(name: 'Dexona', type: 'Tablet', genericName: 'Dexamethasone'),
    MedicineRecommendation(name: 'Dexamethasone', type: 'Tablet', genericName: 'Dexamethasone'),
    MedicineRecommendation(name: 'Dexorange', type: 'Syrup', genericName: 'Iron, Folic Acid & Vitamin B12'),
    MedicineRecommendation(name: 'Dexlansoprazole', type: 'Capsule', genericName: 'Dexlansoprazole'),
    MedicineRecommendation(name: 'Dextromethorphan', type: 'Syrup', genericName: 'Dextromethorphan Hydrobromide'),
    MedicineRecommendation(name: 'Diovan', type: 'Tablet', genericName: 'Valsartan'),
    MedicineRecommendation(name: 'Diazepam', type: 'Tablet', genericName: 'Diazepam'),
    MedicineRecommendation(name: 'Diclofenac', type: 'Tablet', genericName: 'Diclofenac Sodium'),
    MedicineRecommendation(name: 'Diclogesic', type: 'Tablet', genericName: 'Diclofenac & Paracetamol'),
    MedicineRecommendation(name: 'Dicyclomine', type: 'Tablet', genericName: 'Dicyclomine Hydrochloride'),
    MedicineRecommendation(name: 'Diflucan', type: 'Tablet', genericName: 'Fluconazole'),
    MedicineRecommendation(name: 'Digene', type: 'Tablet', genericName: 'Antacid (Magnesium & Aluminium)'),
    MedicineRecommendation(name: 'Digoxin', type: 'Tablet', genericName: 'Digoxin'),
    MedicineRecommendation(name: 'Dilantin', type: 'Capsule', genericName: 'Phenytoin Sodium'),
    MedicineRecommendation(name: 'Diltiazem', type: 'Tablet', genericName: 'Diltiazem Hydrochloride'),
    MedicineRecommendation(name: 'Divalproex', type: 'Tablet', genericName: 'Divalproex Sodium'),
    MedicineRecommendation(name: 'Dolo', type: 'Tablet', genericName: 'Paracetamol'),
    MedicineRecommendation(name: 'Dolo 500', type: 'Tablet', genericName: 'Paracetamol'),
    MedicineRecommendation(name: 'Dolo 650', type: 'Tablet', genericName: 'Paracetamol'),
    MedicineRecommendation(name: 'Dolokind', type: 'Tablet', genericName: 'Aceclofenac'),
    MedicineRecommendation(name: 'Domperidone', type: 'Tablet', genericName: 'Domperidone'),
    MedicineRecommendation(name: 'Domstal', type: 'Tablet', genericName: 'Domperidone'),
    MedicineRecommendation(name: 'Donepezil', type: 'Tablet', genericName: 'Donepezil Hydrochloride'),
    MedicineRecommendation(name: 'Dorzolamide', type: 'Drops', genericName: 'Dorzolamide'),
    MedicineRecommendation(name: 'Doxazosin', type: 'Tablet', genericName: 'Doxazosin'),
    MedicineRecommendation(name: 'Doxofylline', type: 'Tablet', genericName: 'Doxofylline'),
    MedicineRecommendation(name: 'Doxycycline', type: 'Capsule', genericName: 'Doxycycline'),
    MedicineRecommendation(name: 'Doxypal', type: 'Capsule', genericName: 'Doxycycline'),
    MedicineRecommendation(name: 'Dramamine', type: 'Tablet', genericName: 'Dimenhydrinate'),
    MedicineRecommendation(name: 'Drotaverine', type: 'Tablet', genericName: 'Drotaverine Hydrochloride'),
    MedicineRecommendation(name: 'Drotin', type: 'Tablet', genericName: 'Drotaverine'),
    MedicineRecommendation(name: 'Duolin', type: 'Inhaler', genericName: 'Levosalbutamol & Ipratropium'),
    MedicineRecommendation(name: 'Dulcolax', type: 'Tablet', genericName: 'Bisacodyl'),
    MedicineRecommendation(name: 'Duloxetine', type: 'Capsule', genericName: 'Duloxetine Hydrochloride'),
    MedicineRecommendation(name: 'Dutasteride', type: 'Capsule', genericName: 'Dutasteride'),
    MedicineRecommendation(name: 'Duphaston', type: 'Tablet', genericName: 'Dydrogesterone'),
    MedicineRecommendation(name: 'Dynapar', type: 'Tablet', genericName: 'Diclofenac Sodium'),
    MedicineRecommendation(name: 'Dytor', type: 'Tablet', genericName: 'Torsemide'),

    // E
    MedicineRecommendation(name: 'Ebastine', type: 'Tablet', genericName: 'Ebastine'),
    MedicineRecommendation(name: 'Ecosprin', type: 'Tablet', genericName: 'Aspirin (Low Dose)'),
    MedicineRecommendation(name: 'Ecosprin AV', type: 'Capsule', genericName: 'Aspirin & Atorvastatin'),
    MedicineRecommendation(name: 'Eldoper', type: 'Capsule', genericName: 'Loperamide'),
    MedicineRecommendation(name: 'Eltroxin', type: 'Tablet', genericName: 'Levothyroxine Sodium'),
    MedicineRecommendation(name: 'Eliquis', type: 'Tablet', genericName: 'Apixaban'),
    MedicineRecommendation(name: 'Emeset', type: 'Tablet', genericName: 'Ondansetron'),
    MedicineRecommendation(name: 'Empagliflozin', type: 'Tablet', genericName: 'Empagliflozin'),
    MedicineRecommendation(name: 'Enalapril', type: 'Tablet', genericName: 'Enalapril Maleate'),
    MedicineRecommendation(name: 'Enam', type: 'Tablet', genericName: 'Enalapril'),
    MedicineRecommendation(name: 'Enoxaparin', type: 'Injection', genericName: 'Enoxaparin Sodium'),
    MedicineRecommendation(name: 'Entresto', type: 'Tablet', genericName: 'Sacubitril & Valsartan'),
    MedicineRecommendation(name: 'Epanutin', type: 'Capsule', genericName: 'Phenytoin'),
    MedicineRecommendation(name: 'Erythrocin', type: 'Tablet', genericName: 'Erythromycin Stearate'),
    MedicineRecommendation(name: 'Erythromycin', type: 'Tablet', genericName: 'Erythromycin'),
    MedicineRecommendation(name: 'Escitalopram', type: 'Tablet', genericName: 'Escitalopram Oxalate'),
    MedicineRecommendation(name: 'Esomeprazole', type: 'Tablet', genericName: 'Esomeprazole'),
    MedicineRecommendation(name: 'Estriol', type: 'Cream', genericName: 'Estriol'),
    MedicineRecommendation(name: 'Etoricoxib', type: 'Tablet', genericName: 'Etoricoxib'),
    MedicineRecommendation(name: 'Evion', type: 'Capsule', genericName: 'Tocopheryl Acetate (Vitamin E)'),
    MedicineRecommendation(name: 'Ezetimibe', type: 'Tablet', genericName: 'Ezetimibe'),

    // F
    MedicineRecommendation(name: 'Famotidine', type: 'Tablet', genericName: 'Famotidine'),
    MedicineRecommendation(name: 'Febuxostat', type: 'Tablet', genericName: 'Febuxostat'),
    MedicineRecommendation(name: 'Febutaz', type: 'Tablet', genericName: 'Febuxostat'),
    MedicineRecommendation(name: 'Fenofibrate', type: 'Tablet', genericName: 'Fenofibrate'),
    MedicineRecommendation(name: 'Fexofenadine', type: 'Tablet', genericName: 'Fexofenadine Hydrochloride'),
    MedicineRecommendation(name: 'Flagyl', type: 'Tablet', genericName: 'Metronidazole'),
    MedicineRecommendation(name: 'Flexon', type: 'Tablet', genericName: 'Ibuprofen & Paracetamol'),
    MedicineRecommendation(name: 'Flomist', type: 'Nasal Spray', genericName: 'Fluticasone Propionate'),
    MedicineRecommendation(name: 'Floxin', type: 'Tablet', genericName: 'Ofloxacin'),
    MedicineRecommendation(name: 'Fluconazole', type: 'Tablet', genericName: 'Fluconazole'),
    MedicineRecommendation(name: 'Flunarizine', type: 'Tablet', genericName: 'Flunarizine'),
    MedicineRecommendation(name: 'Flunil', type: 'Capsule', genericName: 'Fluoxetine'),
    MedicineRecommendation(name: 'Fluoxetine', type: 'Capsule', genericName: 'Fluoxetine Hydrochloride'),
    MedicineRecommendation(name: 'Fluticasone', type: 'Inhaler', genericName: 'Fluticasone Propionate'),
    MedicineRecommendation(name: 'Folvite', type: 'Tablet', genericName: 'Folic Acid'),
    MedicineRecommendation(name: 'Folic Acid', type: 'Tablet', genericName: 'Vitamin B9'),
    MedicineRecommendation(name: 'Foracort', type: 'Inhaler', genericName: 'Formoterol & Budesonide'),
    MedicineRecommendation(name: 'Fortamet', type: 'Tablet', genericName: 'Metformin'),
    MedicineRecommendation(name: 'Forxiga', type: 'Tablet', genericName: 'Dapagliflozin'),
    MedicineRecommendation(name: 'Fosamax', type: 'Tablet', genericName: 'Alendronate Sodium'),
    MedicineRecommendation(name: 'Frusemide', type: 'Tablet', genericName: 'Furosemide'),
    MedicineRecommendation(name: 'Fucidin Cream', type: 'Cream', genericName: 'Fusidic Acid'),
    MedicineRecommendation(name: 'Furadantin', type: 'Tablet', genericName: 'Nitrofurantoin'),
    MedicineRecommendation(name: 'Furosemide', type: 'Tablet', genericName: 'Furosemide'),
    MedicineRecommendation(name: 'Fusidic Acid', type: 'Ointment', genericName: 'Fusidic Acid'),

    // G
    MedicineRecommendation(name: 'Gabapentin', type: 'Tablet', genericName: 'Gabapentin'),
    MedicineRecommendation(name: 'Gabapin', type: 'Tablet', genericName: 'Gabapentin'),
    MedicineRecommendation(name: 'Galvus', type: 'Tablet', genericName: 'Vildagliptin'),
    MedicineRecommendation(name: 'Ganaton', type: 'Tablet', genericName: 'Itopride Hydrochloride'),
    MedicineRecommendation(name: 'Gelusil', type: 'Syrup', genericName: 'Aluminium hydroxide & Dimethicone'),
    MedicineRecommendation(name: 'Gemfibrozil', type: 'Tablet', genericName: 'Gemfibrozil'),
    MedicineRecommendation(name: 'Gantanol', type: 'Tablet', genericName: 'Sulfamethoxazole'),
    MedicineRecommendation(name: 'Genthimicin', type: 'Cream', genericName: 'Gentamicin'),
    MedicineRecommendation(name: 'Gemcal', type: 'Capsule', genericName: 'Calcitriol & Calcium'),
    MedicineRecommendation(name: 'Glaritus', type: 'Injection', genericName: 'Insulin Glargine'),
    MedicineRecommendation(name: 'Glibenclamide', type: 'Tablet', genericName: 'Glibenclamide'),
    MedicineRecommendation(name: 'Gliclazide', type: 'Tablet', genericName: 'Gliclazide'),
    MedicineRecommendation(name: 'Glimepiride', type: 'Tablet', genericName: 'Glimepiride'),
    MedicineRecommendation(name: 'Glipizide', type: 'Tablet', genericName: 'Glipizide'),
    MedicineRecommendation(name: 'Glucobay', type: 'Tablet', genericName: 'Acarbose'),
    MedicineRecommendation(name: 'Glucophage', type: 'Tablet', genericName: 'Metformin Hydrochloride'),
    MedicineRecommendation(name: 'Glucosamine', type: 'Tablet', genericName: 'Glucosamine'),
    MedicineRecommendation(name: 'Glucotrol', type: 'Tablet', genericName: 'Glipizide'),
    MedicineRecommendation(name: 'Glycomet', type: 'Tablet', genericName: 'Metformin'),
    MedicineRecommendation(name: 'Glycomet GP1', type: 'Tablet', genericName: 'Metformin & Glimepiride'),
    MedicineRecommendation(name: 'Glycomet GP2', type: 'Tablet', genericName: 'Metformin & Glimepiride'),
    MedicineRecommendation(name: 'Glynase', type: 'Tablet', genericName: 'Glipizide'),
    MedicineRecommendation(name: 'Grilinctus', type: 'Syrup', genericName: 'Ammonium Chloride & Dextromethorphan'),
    MedicineRecommendation(name: 'Grisovin', type: 'Tablet', genericName: 'Griseofulvin'),

    // H
    MedicineRecommendation(name: 'Haloperidol', type: 'Tablet', genericName: 'Haloperidol'),
    MedicineRecommendation(name: 'Haloperidol Decanoate', type: 'Injection', genericName: 'Haloperidol'),
    MedicineRecommendation(name: 'Hapenz', type: 'Syrup', genericName: 'Alpinia galanga & Lysine'),
    MedicineRecommendation(name: 'Havrix', type: 'Injection', genericName: 'Hepatitis A Vaccine'),
    MedicineRecommendation(name: 'Hcard', type: 'Tablet', genericName: 'Ramipril'),
    MedicineRecommendation(name: 'Hene', type: 'Tablet', genericName: 'Iron & Folic Acid'),
    MedicineRecommendation(name: 'Heparin', type: 'Injection', genericName: 'Heparin Sodium'),
    MedicineRecommendation(name: 'Himalaya Liv 52', type: 'Tablet', genericName: 'Herbal Liver Supplement'),
    MedicineRecommendation(name: 'Himalaya Septilin', type: 'Tablet', genericName: 'Immunity Booster Supplement'),
    MedicineRecommendation(name: 'Humalog', type: 'Injection', genericName: 'Insulin Lispro'),
    MedicineRecommendation(name: 'Huminsulin', type: 'Injection', genericName: 'Human Insulin'),
    MedicineRecommendation(name: 'Hydralazine', type: 'Tablet', genericName: 'Hydralazine Hydrochloride'),
    MedicineRecommendation(name: 'Hydrochlorothiazide', type: 'Tablet', genericName: 'Hydrochlorothiazide'),
    MedicineRecommendation(name: 'Hydrocodone', type: 'Tablet', genericName: 'Hydrocodone Bitartrate'),
    MedicineRecommendation(name: 'Hydrocortisone', type: 'Cream', genericName: 'Hydrocortisone'),
    MedicineRecommendation(name: 'Hydrosure', type: 'Tablet', genericName: 'Hydrochlorothiazide'),
    MedicineRecommendation(name: 'Hydroxyzine', type: 'Tablet', genericName: 'Hydroxyzine Hydrochloride'),
    MedicineRecommendation(name: 'Hyocimax', type: 'Tablet', genericName: 'Hyoscine Butylbromide'),
    MedicineRecommendation(name: 'Hytrin', type: 'Tablet', genericName: 'Terazosin Hydrochloride'),

    // I
    MedicineRecommendation(name: 'Ibuprofen', type: 'Tablet', genericName: 'Ibuprofen'),
    MedicineRecommendation(name: 'Imipramine', type: 'Tablet', genericName: 'Imipramine'),
    MedicineRecommendation(name: 'Imodium', type: 'Capsule', genericName: 'Loperamide Hydrochloride'),
    MedicineRecommendation(name: 'Imuran', type: 'Tablet', genericName: 'Azathioprine'),
    MedicineRecommendation(name: 'Indapamide', type: 'Tablet', genericName: 'Indapamide'),
    MedicineRecommendation(name: 'Inderal', type: 'Tablet', genericName: 'Propranolol Hydrochloride'),
    MedicineRecommendation(name: 'Indomethacin', type: 'Capsule', genericName: 'Indomethacin'),
    MedicineRecommendation(name: 'Insulatard', type: 'Injection', genericName: 'Isophane Insulin (NPH)'),
    MedicineRecommendation(name: 'Insulin', type: 'Injection', genericName: 'Insulin Human'),
    MedicineRecommendation(name: 'Intagesic', type: 'Tablet', genericName: 'Diclofenac & Paracetamol'),
    MedicineRecommendation(name: 'Iosart', type: 'Tablet', genericName: 'Losartan'),
    MedicineRecommendation(name: 'Ipratropium', type: 'Inhaler', genericName: 'Ipratropium Bromide'),
    MedicineRecommendation(name: 'Irovel', type: 'Tablet', genericName: 'Irbesartan'),
    MedicineRecommendation(name: 'Isentress', type: 'Tablet', genericName: 'Raltegravir'),
    MedicineRecommendation(name: 'Ismo', type: 'Tablet', genericName: 'Isosorbide Mononitrate'),
    MedicineRecommendation(name: 'Isordil', type: 'Tablet', genericName: 'Isosorbide Dinitrate'),
    MedicineRecommendation(name: 'Isosorbide Mononitrate', type: 'Tablet', genericName: 'Isosorbide Mononitrate'),
    MedicineRecommendation(name: 'Isotretinoin', type: 'Capsule', genericName: 'Isotretinoin'),
    MedicineRecommendation(name: 'Itopride', type: 'Tablet', genericName: 'Itopride Hydrochloride'),
    MedicineRecommendation(name: 'Ivermectin', type: 'Tablet', genericName: 'Ivermectin'),
    MedicineRecommendation(name: 'Ivercor', type: 'Tablet', genericName: 'Ivermectin'),

    // J
    MedicineRecommendation(name: 'Janumet', type: 'Tablet', genericName: 'Sitagliptin & Metformin'),
    MedicineRecommendation(name: 'Januvia', type: 'Tablet', genericName: 'Sitagliptin Phosphate'),
    MedicineRecommendation(name: 'Jardiance', type: 'Tablet', genericName: 'Empagliflozin'),
    MedicineRecommendation(name: 'Jentadueto', type: 'Tablet', genericName: 'Linagliptin & Metformin'),
    MedicineRecommendation(name: 'Jevtana', type: 'Injection', genericName: 'Cabazitaxel'),
    MedicineRecommendation(name: 'Jublia', type: 'Solution', genericName: 'Efinaconazole'),

    // K
    MedicineRecommendation(name: 'Keflex', type: 'Capsule', genericName: 'Cephalexin'),
    MedicineRecommendation(name: 'Kenacort', type: 'Tablet', genericName: 'Triamcinolone'),
    MedicineRecommendation(name: 'Keppra', type: 'Tablet', genericName: 'Levetiracetam'),
    MedicineRecommendation(name: 'Ketoconazole', type: 'Cream', genericName: 'Ketoconazole'),
    MedicineRecommendation(name: 'Ketorolac', type: 'Tablet', genericName: 'Ketorolac Tromethamine'),
    MedicineRecommendation(name: 'Ketorol', type: 'Tablet', genericName: 'Ketorolac'),
    MedicineRecommendation(name: 'Ketof', type: 'Syrup', genericName: 'Ketotifen'),
    MedicineRecommendation(name: 'Klonopin', type: 'Tablet', genericName: 'Clonazepam'),
    MedicineRecommendation(name: 'K-Lyte', type: 'Tablet', genericName: 'Potassium Bicarbonate'),

    // L
    MedicineRecommendation(name: 'Labetalol', type: 'Tablet', genericName: 'Labetalol Hydrochloride'),
    MedicineRecommendation(name: 'Lactulose', type: 'Syrup', genericName: 'Lactulose'),
    MedicineRecommendation(name: 'Lamictin', type: 'Tablet', genericName: 'Lamotrigine'),
    MedicineRecommendation(name: 'Lamictal', type: 'Tablet', genericName: 'Lamotrigine'),
    MedicineRecommendation(name: 'Lamivudine', type: 'Tablet', genericName: 'Lamivudine'),
    MedicineRecommendation(name: 'Lansoprazole', type: 'Capsule', genericName: 'Lansoprazole'),
    MedicineRecommendation(name: 'Lantus', type: 'Injection', genericName: 'Insulin Glargine'),
    MedicineRecommendation(name: 'Laratine', type: 'Tablet', genericName: 'Loratadine'),
    MedicineRecommendation(name: 'Lasix', type: 'Tablet', genericName: 'Furosemide'),
    MedicineRecommendation(name: 'Latanoprost', type: 'Drops', genericName: 'Latanoprost'),
    MedicineRecommendation(name: 'Leflunomide', type: 'Tablet', genericName: 'Leflunomide'),
    MedicineRecommendation(name: 'Levetiracetam', type: 'Tablet', genericName: 'Levetiracetam'),
    MedicineRecommendation(name: 'Levocetirizine', type: 'Tablet', genericName: 'Levocetirizine Dihydrochloride'),
    MedicineRecommendation(name: 'Levofloxacin', type: 'Tablet', genericName: 'Levofloxacin'),
    MedicineRecommendation(name: 'Levolin', type: 'Inhaler', genericName: 'Levosalbutamol'),
    MedicineRecommendation(name: 'Levosalbutamol', type: 'Inhaler', genericName: 'Levosalbutamol'),
    MedicineRecommendation(name: 'Levothyroxine', type: 'Tablet', genericName: 'Levothyroxine Sodium'),
    MedicineRecommendation(name: 'Lexapro', type: 'Tablet', genericName: 'Escitalopram Oxalate'),
    MedicineRecommendation(name: 'L-Hist', type: 'Tablet', genericName: 'Levocetirizine'),
    MedicineRecommendation(name: 'Lioresal', type: 'Tablet', genericName: 'Baclofen'),
    MedicineRecommendation(name: 'Limcee', type: 'Tablet', genericName: 'Vitamin C (Ascorbic Acid)'),
    MedicineRecommendation(name: 'Linagliptin', type: 'Tablet', genericName: 'Linagliptin'),
    MedicineRecommendation(name: 'Linezolid', type: 'Tablet', genericName: 'Linezolid'),
    MedicineRecommendation(name: 'Lipvas', type: 'Tablet', genericName: 'Atorvastatin'),
    MedicineRecommendation(name: 'Lipitor', type: 'Tablet', genericName: 'Atorvastatin Calcium'),
    MedicineRecommendation(name: 'Lisinopril', type: 'Tablet', genericName: 'Lisinopril'),
    MedicineRecommendation(name: 'Lizomac', type: 'Tablet', genericName: 'Linezolid'),
    MedicineRecommendation(name: 'Lomefloxacin', type: 'Tablet', genericName: 'Lomefloxacin'),
    MedicineRecommendation(name: 'Lopamide', type: 'Capsule', genericName: 'Loperamide'),
    MedicineRecommendation(name: 'Loperamide', type: 'Capsule', genericName: 'Loperamide Hydrochloride'),
    MedicineRecommendation(name: 'Lopressor', type: 'Tablet', genericName: 'Metoprolol Tartrate'),
    MedicineRecommendation(name: 'Lorativ', type: 'Tablet', genericName: 'Loratadine'),
    MedicineRecommendation(name: 'Loratadine', type: 'Tablet', genericName: 'Loratadine'),
    MedicineRecommendation(name: 'Lorazepam', type: 'Tablet', genericName: 'Lorazepam'),
    MedicineRecommendation(name: 'Loridin', type: 'Tablet', genericName: 'Loratadine'),
    MedicineRecommendation(name: 'Losartan', type: 'Tablet', genericName: 'Losartan Potassium'),
    MedicineRecommendation(name: 'Losar', type: 'Tablet', genericName: 'Losartan'),
    MedicineRecommendation(name: 'Lotensin', type: 'Tablet', genericName: 'Benazepril Hydrochloride'),
    MedicineRecommendation(name: 'Lovastatin', type: 'Tablet', genericName: 'Lovastatin'),
    MedicineRecommendation(name: 'Lovenox', type: 'Injection', genericName: 'Enoxaparin Sodium'),
    MedicineRecommendation(name: 'Lyrica', type: 'Capsule', genericName: 'Pregabalin'),

    // M
    MedicineRecommendation(name: 'Magnex', type: 'Injection', genericName: 'Cefoperazone & Sulbactam'),
    MedicineRecommendation(name: 'Mebendazole', type: 'Tablet', genericName: 'Mebendazole'),
    MedicineRecommendation(name: 'Meftal', type: 'Tablet', genericName: 'Mefenamic Acid'),
    MedicineRecommendation(name: 'Meftal Forte', type: 'Tablet', genericName: 'Mefenamic Acid & Paracetamol'),
    MedicineRecommendation(name: 'Meftal-Spas', type: 'Tablet', genericName: 'Mefenamic Acid & Dicyclomine'),
    MedicineRecommendation(name: 'Mefenamic Acid', type: 'Tablet', genericName: 'Mefenamic Acid'),
    MedicineRecommendation(name: 'Melatonin', type: 'Tablet', genericName: 'Melatonin'),
    MedicineRecommendation(name: 'Meloxicam', type: 'Tablet', genericName: 'Meloxicam'),
    MedicineRecommendation(name: 'Meropenem', type: 'Injection', genericName: 'Meropenem'),
    MedicineRecommendation(name: 'Metrogyl', type: 'Tablet', genericName: 'Metronidazole'),
    MedicineRecommendation(name: 'Metformin', type: 'Tablet', genericName: 'Metformin Hydrochloride'),
    MedicineRecommendation(name: 'Methimazole', type: 'Tablet', genericName: 'Methimazole'),
    MedicineRecommendation(name: 'Methotrexate', type: 'Tablet', genericName: 'Methotrexate'),
    MedicineRecommendation(name: 'Methylcobalamin', type: 'Tablet', genericName: 'Methylcobalamin (Vitamin B12)'),
    MedicineRecommendation(name: 'Methycobal', type: 'Tablet', genericName: 'Methylcobalamin'),
    MedicineRecommendation(name: 'Methylprednisolone', type: 'Tablet', genericName: 'Methylprednisolone'),
    MedicineRecommendation(name: 'Metolar', type: 'Tablet', genericName: 'Metoprolol'),
    MedicineRecommendation(name: 'Metoprolol', type: 'Tablet', genericName: 'Metoprolol Succinate'),
    MedicineRecommendation(name: 'Metosartan', type: 'Tablet', genericName: 'Telmisartan & Metoprolol'),
    MedicineRecommendation(name: 'Metronidazole', type: 'Tablet', genericName: 'Metronidazole'),
    MedicineRecommendation(name: 'Mevacor', type: 'Tablet', genericName: 'Lovastatin'),
    MedicineRecommendation(name: 'Micardis', type: 'Tablet', genericName: 'Telmisartan'),
    MedicineRecommendation(name: 'Minipress', type: 'Tablet', genericName: 'Prazosin Hydrochloride'),
    MedicineRecommendation(name: 'Minocycline', type: 'Capsule', genericName: 'Minocycline Hydrochloride'),
    MedicineRecommendation(name: 'Mirtazapine', type: 'Tablet', genericName: 'Mirtazapine'),
    MedicineRecommendation(name: 'Monocef', type: 'Injection', genericName: 'Ceftriaxone Sodium'),
    MedicineRecommendation(name: 'Monocef-O', type: 'Tablet', genericName: 'Cefpodoxime Proxetil'),
    MedicineRecommendation(name: 'Montelukast', type: 'Tablet', genericName: 'Montelukast Sodium'),
    MedicineRecommendation(name: 'Montair', type: 'Tablet', genericName: 'Montelukast'),
    MedicineRecommendation(name: 'Montair LC', type: 'Tablet', genericName: 'Montelukast & Levocetirizine'),
    MedicineRecommendation(name: 'Morphine', type: 'Injection', genericName: 'Morphine Sulfate'),
    MedicineRecommendation(name: 'Motrin', type: 'Tablet', genericName: 'Ibuprofen'),
    MedicineRecommendation(name: 'Mox 500', type: 'Capsule', genericName: 'Amoxicillin'),
    MedicineRecommendation(name: 'Moxicip', type: 'Drops', genericName: 'Moxifloxacin'),
    MedicineRecommendation(name: 'Moxifloxacin', type: 'Tablet', genericName: 'Moxifloxacin'),
    MedicineRecommendation(name: 'Mucaine Gel', type: 'Syrup', genericName: 'Oxetacaine & Aluminium hydroxide'),
    MedicineRecommendation(name: 'Multivitamin', type: 'Tablet', genericName: 'Multivitamins'),
    MedicineRecommendation(name: 'Mupirocin', type: 'Ointment', genericName: 'Mupirocin'),
    MedicineRecommendation(name: 'Mycophenolate', type: 'Tablet', genericName: 'Mycophenolate Mofetil'),
    MedicineRecommendation(name: 'Myleran', type: 'Tablet', genericName: 'Busulfan'),

    // N
    MedicineRecommendation(name: 'Naltrexone', type: 'Tablet', genericName: 'Naltrexone Hydrochloride'),
    MedicineRecommendation(name: 'Naprosyn', type: 'Tablet', genericName: 'Naproxen'),
    MedicineRecommendation(name: 'Naproxen', type: 'Tablet', genericName: 'Naproxen'),
    MedicineRecommendation(name: 'Nasanex', type: 'Nasal Spray', genericName: 'Mometasone Furoate'),
    MedicineRecommendation(name: 'Nebivolol', type: 'Tablet', genericName: 'Nebivolol'),
    MedicineRecommendation(name: 'Nebicard', type: 'Tablet', genericName: 'Nebivolol'),
    MedicineRecommendation(name: 'Neosporin', type: 'Ointment', genericName: 'Neomycin & Polymyxin B'),
    MedicineRecommendation(name: 'Neo-Mercazole', type: 'Tablet', genericName: 'Carbimazole'),
    MedicineRecommendation(name: 'Nifedipine', type: 'Tablet', genericName: 'Nifedipine'),
    MedicineRecommendation(name: 'Nimesulide', type: 'Tablet', genericName: 'Nimesulide'),
    MedicineRecommendation(name: 'Nimulid', type: 'Tablet', genericName: 'Nimesulide'),
    MedicineRecommendation(name: 'Neurobion', type: 'Tablet', genericName: 'Vitamin B1, B6 & B12'),
    MedicineRecommendation(name: 'Neurobion Forte', type: 'Tablet', genericName: 'Vitamin B-Complex'),
    MedicineRecommendation(name: 'Neurontin', type: 'Capsule', genericName: 'Gabapentin'),
    MedicineRecommendation(name: 'Nexium', type: 'Tablet', genericName: 'Esomeprazole Magnesium'),
    MedicineRecommendation(name: 'Nexito', type: 'Tablet', genericName: 'Escitalopram'),
    MedicineRecommendation(name: 'Nicardia', type: 'Tablet', genericName: 'Nifedipine'),
    MedicineRecommendation(name: 'Nifedipress', type: 'Tablet', genericName: 'Nifedipine'),
    MedicineRecommendation(name: 'Nitrofurantoin', type: 'Tablet', genericName: 'Nitrofurantoin'),
    MedicineRecommendation(name: 'Nitroglycerin', type: 'Tablet', genericName: 'Nitroglycerin'),
    MedicineRecommendation(name: 'Nizral', type: 'Shampoo', genericName: 'Ketoconazole'),
    MedicineRecommendation(name: 'Nolvadex', type: 'Tablet', genericName: 'Tamoxifen Citrate'),
    MedicineRecommendation(name: 'Norilet', type: 'Tablet', genericName: 'Norfloxacin'),
    MedicineRecommendation(name: 'Norfloxacin', type: 'Tablet', genericName: 'Norfloxacin'),
    MedicineRecommendation(name: 'Norvasc', type: 'Tablet', genericName: 'Amlodipine Besylate'),
    MedicineRecommendation(name: 'Novomix', type: 'Injection', genericName: 'Insulin Aspart'),
    MedicineRecommendation(name: 'Novonorm', type: 'Tablet', genericName: 'Repaglinide'),
    MedicineRecommendation(name: 'Nucoxia', type: 'Tablet', genericName: 'Etoricoxib'),

    // O
    MedicineRecommendation(name: 'Ofloxacin', type: 'Tablet', genericName: 'Ofloxacin'),
    MedicineRecommendation(name: 'Oframax', type: 'Injection', genericName: 'Ceftriaxone'),
    MedicineRecommendation(name: 'Olanzapine', type: 'Tablet', genericName: 'Olanzapine'),
    MedicineRecommendation(name: 'Olaweb', type: 'Tablet', genericName: 'Olanzapine'),
    MedicineRecommendation(name: 'Olmesartan', type: 'Tablet', genericName: 'Olmesartan Medoxomil'),
    MedicineRecommendation(name: 'Olmezest', type: 'Tablet', genericName: 'Olmesartan'),
    MedicineRecommendation(name: 'Olyster', type: 'Tablet', genericName: 'Olanzapine'),
    MedicineRecommendation(name: 'Omez', type: 'Capsule', genericName: 'Omeprazole'),
    MedicineRecommendation(name: 'Omez D', type: 'Capsule', genericName: 'Omeprazole & Domperidone'),
    MedicineRecommendation(name: 'Omeprazole', type: 'Capsule', genericName: 'Omeprazole'),
    MedicineRecommendation(name: 'Omega-3 Fish Oil', type: 'Capsule', genericName: 'Omega-3 Fatty Acids'),
    MedicineRecommendation(name: 'Ondansetron', type: 'Tablet', genericName: 'Ondansetron Hydrochloride'),
    MedicineRecommendation(name: 'Orlistat', type: 'Capsule', genericName: 'Orlistat'),
    MedicineRecommendation(name: 'Orofer XT', type: 'Tablet', genericName: 'Ferrous Ascorbate & Folic Acid'),
    MedicineRecommendation(name: 'Oseltamivir', type: 'Capsule', genericName: 'Oseltamivir Phosphate'),
    MedicineRecommendation(name: 'Otrivin', type: 'Nasal Spray', genericName: 'Xylometazoline Hydrochloride'),
    MedicineRecommendation(name: 'Oxcarbazepine', type: 'Tablet', genericName: 'Oxcarbazepine'),
    MedicineRecommendation(name: 'Oxybutynin', type: 'Tablet', genericName: 'Oxybutynin Chloride'),
    MedicineRecommendation(name: 'Oxycodone', type: 'Tablet', genericName: 'Oxycodone Hydrochloride'),

    // P
    MedicineRecommendation(name: 'Paclitaxel', type: 'Injection', genericName: 'Paclitaxel'),
    MedicineRecommendation(name: 'Pan 40', type: 'Tablet', genericName: 'Pantoprazole'),
    MedicineRecommendation(name: 'Pan-D', type: 'Tablet', genericName: 'Pantoprazole & Domperidone'),
    MedicineRecommendation(name: 'Panadol', type: 'Tablet', genericName: 'Paracetamol'),
    MedicineRecommendation(name: 'Pantocid', type: 'Tablet', genericName: 'Pantoprazole'),
    MedicineRecommendation(name: 'Pantop', type: 'Tablet', genericName: 'Pantoprazole'),
    MedicineRecommendation(name: 'Pantoprazole', type: 'Tablet', genericName: 'Pantoprazole Sodium'),
    MedicineRecommendation(name: 'Paracetamol', type: 'Tablet', genericName: 'Paracetamol / Acetaminophen'),
    MedicineRecommendation(name: 'Paroxetine', type: 'Tablet', genericName: 'Paroxetine Hydrochloride'),
    MedicineRecommendation(name: 'Pamelor', type: 'Capsule', genericName: 'Nortriptyline Hydrochloride'),
    MedicineRecommendation(name: 'Penicillin', type: 'Capsule', genericName: 'Penicillin V Potassium'),
    MedicineRecommendation(name: 'Pepcid', type: 'Tablet', genericName: 'Famotidine'),
    MedicineRecommendation(name: 'Permethrin', type: 'Cream', genericName: 'Permethrin'),
    MedicineRecommendation(name: 'Pexep', type: 'Tablet', genericName: 'Paroxetine'),
    MedicineRecommendation(name: 'Pheniramine', type: 'Tablet', genericName: 'Pheniramine Maleate'),
    MedicineRecommendation(name: 'Phenobarbital', type: 'Tablet', genericName: 'Phenobarbital'),
    MedicineRecommendation(name: 'Phenytoin', type: 'Capsule', genericName: 'Phenytoin Sodium'),
    MedicineRecommendation(name: 'Pilocar', type: 'Drops', genericName: 'Pilocarpine'),
    MedicineRecommendation(name: 'Pioglitazone', type: 'Tablet', genericName: 'Pioglitazone Hydrochloride'),
    MedicineRecommendation(name: 'Pioz', type: 'Tablet', genericName: 'Pioglitazone'),
    MedicineRecommendation(name: 'Piperacillin', type: 'Injection', genericName: 'Piperacillin & Tazobactam'),
    MedicineRecommendation(name: 'Piroxicam', type: 'Capsule', genericName: 'Piroxicam'),
    MedicineRecommendation(name: 'Plaquenil', type: 'Tablet', genericName: 'Hydroxychloroquine Sulfate'),
    MedicineRecommendation(name: 'Plavix', type: 'Tablet', genericName: 'Clopidogrel Bisulfate'),
    MedicineRecommendation(name: 'Pradaxa', type: 'Capsule', genericName: 'Dabigatran Etexilate'),
    MedicineRecommendation(name: 'Pramipexole', type: 'Tablet', genericName: 'Pramipexole'),
    MedicineRecommendation(name: 'Pravachol', type: 'Tablet', genericName: 'Pravastatin Sodium'),
    MedicineRecommendation(name: 'Prasugrel', type: 'Tablet', genericName: 'Prasugrel'),
    MedicineRecommendation(name: 'Prasita', type: 'Tablet', genericName: 'Prasugrel'),
    MedicineRecommendation(name: 'Prazosin', type: 'Tablet', genericName: 'Prazosin Hydrochloride'),
    MedicineRecommendation(name: 'Prednisolone', type: 'Tablet', genericName: 'Prednisolone'),
    MedicineRecommendation(name: 'Prednisone', type: 'Tablet', genericName: 'Prednisone'),
    MedicineRecommendation(name: 'Pregabalin', type: 'Capsule', genericName: 'Pregabalin'),
    MedicineRecommendation(name: 'Pregacip', type: 'Capsule', genericName: 'Pregabalin'),
    MedicineRecommendation(name: 'Premarin', type: 'Tablet', genericName: 'Conjugated Estrogens'),
    MedicineRecommendation(name: 'Prilosec', type: 'Capsule', genericName: 'Omeprazole'),
    MedicineRecommendation(name: 'Primidone', type: 'Tablet', genericName: 'Primidone'),
    MedicineRecommendation(name: 'Procardia', type: 'Tablet', genericName: 'Nifedipine'),
    MedicineRecommendation(name: 'Progesterone', type: 'Capsule', genericName: 'Progesterone'),
    MedicineRecommendation(name: 'Promethazine', type: 'Tablet', genericName: 'Promethazine Hydrochloride'),
    MedicineRecommendation(name: 'Propranolol', type: 'Tablet', genericName: 'Propranolol Hydrochloride'),
    MedicineRecommendation(name: 'Propylthiouracil', type: 'Tablet', genericName: 'Propylthiouracil'),
    MedicineRecommendation(name: 'Proscar', type: 'Tablet', genericName: 'Finasteride'),
    MedicineRecommendation(name: 'Prozac', type: 'Capsule', genericName: 'Fluoxetine Hydrochloride'),
    MedicineRecommendation(name: 'Pulmicort', type: 'Inhaler', genericName: 'Budesonide'),
    MedicineRecommendation(name: 'Purinethol', type: 'Tablet', genericName: 'Mercaptopurine'),
    MedicineRecommendation(name: 'Pyrantel Pamoate', type: 'Tablet', genericName: 'Pyrantel Pamoate'),
    MedicineRecommendation(name: 'Pyrazinamide', type: 'Tablet', genericName: 'Pyrazinamide'),
    MedicineRecommendation(name: 'Pyridoxine', type: 'Tablet', genericName: 'Vitamin B6'),

    // R
    MedicineRecommendation(name: 'Rabeprazole', type: 'Tablet', genericName: 'Rabeprazole Sodium'),
    MedicineRecommendation(name: 'Rablet', type: 'Tablet', genericName: 'Rabeprazole'),
    MedicineRecommendation(name: 'Racecadotril', type: 'Capsule', genericName: 'Racecadotril'),
    MedicineRecommendation(name: 'Raloxifene', type: 'Tablet', genericName: 'Raloxifene Hydrochloride'),
    MedicineRecommendation(name: 'Ramipril', type: 'Tablet', genericName: 'Ramipril'),
    MedicineRecommendation(name: 'Ranitidine', type: 'Tablet', genericName: 'Ranitidine Hydrochloride'),
    MedicineRecommendation(name: 'Rantac', type: 'Tablet', genericName: 'Ranitidine'),
    MedicineRecommendation(name: 'Reclimet', type: 'Tablet', genericName: 'Gliclazide & Metformin'),
    MedicineRecommendation(name: 'Reglan', type: 'Tablet', genericName: 'Metoclopramide Hydrochloride'),
    MedicineRecommendation(name: 'Remeron', type: 'Tablet', genericName: 'Mirtazapine'),
    MedicineRecommendation(name: 'Repaglinide', type: 'Tablet', genericName: 'Repaglinide'),
    MedicineRecommendation(name: 'Restoril', type: 'Capsule', genericName: 'Temazepam'),
    MedicineRecommendation(name: 'Revital', type: 'Capsule', genericName: 'Multivitamins & Ginseng'),
    MedicineRecommendation(name: 'Rcifax', type: 'Tablet', genericName: 'Rifaximin'),
    MedicineRecommendation(name: 'Rifaximin', type: 'Tablet', genericName: 'Rifaximin'),
    MedicineRecommendation(name: 'Rinvoq', type: 'Tablet', genericName: 'Upadacitinib'),
    MedicineRecommendation(name: 'Risperdal', type: 'Tablet', genericName: 'Risperidone'),
    MedicineRecommendation(name: 'Risperidone', type: 'Tablet', genericName: 'Risperidone'),
    MedicineRecommendation(name: 'Ritalin', type: 'Tablet', genericName: 'Methylphenidate Hydrochloride'),
    MedicineRecommendation(name: 'Rivaroxaban', type: 'Tablet', genericName: 'Rivaroxaban'),
    MedicineRecommendation(name: 'Roseday', type: 'Tablet', genericName: 'Rosuvastatin'),
    MedicineRecommendation(name: 'Rosuvas', type: 'Tablet', genericName: 'Rosuvastatin'),
    MedicineRecommendation(name: 'Rosuvastatin', type: 'Tablet', genericName: 'Rosuvastatin Calcium'),
    MedicineRecommendation(name: 'Roxithromycin', type: 'Tablet', genericName: 'Roxithromycin'),
    MedicineRecommendation(name: 'Roxid', type: 'Tablet', genericName: 'Roxithromycin'),
    MedicineRecommendation(name: 'Rythmol', type: 'Tablet', genericName: 'Propafenone Hydrochloride'),

    // S
    MedicineRecommendation(name: 'Salbutamol', type: 'Inhaler', genericName: 'Salbutamol / Albuterol'),
    MedicineRecommendation(name: 'Salmeterol', type: 'Inhaler', genericName: 'Salmeterol Xinafoate'),
    MedicineRecommendation(name: 'Saridon', type: 'Tablet', genericName: 'Paracetamol, Propyphenazone & Caffeine'),
    MedicineRecommendation(name: 'Secnidazole', type: 'Tablet', genericName: 'Secnidazole'),
    MedicineRecommendation(name: 'Sectral', type: 'Capsule', genericName: 'Acebutolol Hydrochloride'),
    MedicineRecommendation(name: 'Sennoside', type: 'Tablet', genericName: 'Senna Extract'),
    MedicineRecommendation(name: 'Sensival', type: 'Tablet', genericName: 'Nortriptyline'),
    MedicineRecommendation(name: 'Seroflo', type: 'Inhaler', genericName: 'Salmeterol & Fluticasone'),
    MedicineRecommendation(name: 'Seroquel', type: 'Tablet', genericName: 'Quetiapine Fumarate'),
    MedicineRecommendation(name: 'Sertraline', type: 'Tablet', genericName: 'Sertraline Hydrochloride'),
    MedicineRecommendation(name: 'Sertima', type: 'Tablet', genericName: 'Sertraline'),
    MedicineRecommendation(name: 'Shelcal', type: 'Tablet', genericName: 'Calcium & Vitamin D3'),
    MedicineRecommendation(name: 'Supradyn', type: 'Tablet', genericName: 'Multivitamins & Minerals'),
    MedicineRecommendation(name: 'Silodosin', type: 'Capsule', genericName: 'Silodosin'),
    MedicineRecommendation(name: 'Sildenafil', type: 'Tablet', genericName: 'Sildenafil Citrate'),
    MedicineRecommendation(name: 'Simvastatin', type: 'Tablet', genericName: 'Simvastatin'),
    MedicineRecommendation(name: 'Simvotin', type: 'Tablet', genericName: 'Simvastatin'),
    MedicineRecommendation(name: 'Sinarest', type: 'Tablet', genericName: 'Paracetamol, Phenylephrine & Chlorpheniramine'),
    MedicineRecommendation(name: 'Singulair', type: 'Tablet', genericName: 'Montelukast Sodium'),
    MedicineRecommendation(name: 'Sirdalud', type: 'Tablet', genericName: 'Tizanidine Hydrochloride'),
    MedicineRecommendation(name: 'Sitagliptin', type: 'Tablet', genericName: 'Sitagliptin Phosphate'),
    MedicineRecommendation(name: 'Sorbitrate', type: 'Tablet', genericName: 'Isosorbide Dinitrate'),
    MedicineRecommendation(name: 'Solvin Cold', type: 'Tablet', genericName: 'Paracetamol & Phenylephrine'),
    MedicineRecommendation(name: 'Spironolactone', type: 'Tablet', genericName: 'Spironolactone'),
    MedicineRecommendation(name: 'Sporanox', type: 'Capsule', genericName: 'Itraconazole'),
    MedicineRecommendation(name: 'Stilnox', type: 'Tablet', genericName: 'Zolpidem Tartrate'),
    MedicineRecommendation(name: 'Sucralfate', type: 'Suspension', genericName: 'Sucralfate'),
    MedicineRecommendation(name: 'Sudafed', type: 'Tablet', genericName: 'Pseudoephedrine Hydrochloride'),
    MedicineRecommendation(name: 'Sulfasalazine', type: 'Tablet', genericName: 'Sulfasalazine'),
    MedicineRecommendation(name: 'Sumatriptan', type: 'Tablet', genericName: 'Sumatriptan Succinate'),
    MedicineRecommendation(name: 'Sustiva', type: 'Capsule', genericName: 'Efavirenz'),
    MedicineRecommendation(name: 'Symbicort', type: 'Inhaler', genericName: 'Budesonide & Formoterol Fumarate'),
    MedicineRecommendation(name: 'Synthroid', type: 'Tablet', genericName: 'Levothyroxine Sodium'),

    // T
    MedicineRecommendation(name: 'Tacrolimus', type: 'Capsule', genericName: 'Tacrolimus'),
    MedicineRecommendation(name: 'Tadalafil', type: 'Tablet', genericName: 'Tadalafil'),
    MedicineRecommendation(name: 'Tagamet', type: 'Tablet', genericName: 'Cimetidine'),
    MedicineRecommendation(name: 'Taxim-O', type: 'Tablet', genericName: 'Cefixime'),
    MedicineRecommendation(name: 'Tazact', type: 'Injection', genericName: 'Piperacillin & Tazobactam'),
    MedicineRecommendation(name: 'Tegretol', type: 'Tablet', genericName: 'Carbamazepine'),
    MedicineRecommendation(name: 'Telma 40', type: 'Tablet', genericName: 'Telmisartan'),
    MedicineRecommendation(name: 'Telma H', type: 'Tablet', genericName: 'Telmisartan & Hydrochlorothiazide'),
    MedicineRecommendation(name: 'Telmikind', type: 'Tablet', genericName: 'Telmisartan'),
    MedicineRecommendation(name: 'Telmisartan', type: 'Tablet', genericName: 'Telmisartan'),
    MedicineRecommendation(name: 'Temazepam', type: 'Capsule', genericName: 'Temazepam'),
    MedicineRecommendation(name: 'Teneligliptin', type: 'Tablet', genericName: 'Teneligliptin'),
    MedicineRecommendation(name: 'Tenecteplase', type: 'Injection', genericName: 'Tenecteplase'),
    MedicineRecommendation(name: 'Tenglyn', type: 'Tablet', genericName: 'Teneligliptin'),
    MedicineRecommendation(name: 'Tenormin', type: 'Tablet', genericName: 'Atenolol'),
    MedicineRecommendation(name: 'Tenovate Cream', type: 'Cream', genericName: 'Clobetasol Propionate'),
    MedicineRecommendation(name: 'Terazosin', type: 'Tablet', genericName: 'Terazosin'),
    MedicineRecommendation(name: 'Terbinafine', type: 'Tablet', genericName: 'Terbinafine Hydrochloride'),
    MedicineRecommendation(name: 'Terbinaforce', type: 'Tablet', genericName: 'Terbinafine'),
    MedicineRecommendation(name: 'Theophylline', type: 'Tablet', genericName: 'Theophylline'),
    MedicineRecommendation(name: 'Thyronorm', type: 'Tablet', genericName: 'Levothyroxine Sodium'),
    MedicineRecommendation(name: 'Throxine', type: 'Tablet', genericName: 'Levothyroxine'),
    MedicineRecommendation(name: 'Ticagrelor', type: 'Tablet', genericName: 'Ticagrelor'),
    MedicineRecommendation(name: 'Ticlopidine', type: 'Tablet', genericName: 'Ticlopidine Hydrochloride'),
    MedicineRecommendation(name: 'Tizanidine', type: 'Tablet', genericName: 'Tizanidine Hydrochloride'),
    MedicineRecommendation(name: 'Tobramycin', type: 'Drops', genericName: 'Tobramycin'),
    MedicineRecommendation(name: 'Tofranil', type: 'Tablet', genericName: 'Imipramine Hydrochloride'),
    MedicineRecommendation(name: 'Topamax', type: 'Tablet', genericName: 'Topiramate'),
    MedicineRecommendation(name: 'Topiramate', type: 'Tablet', genericName: 'Topiramate'),
    MedicineRecommendation(name: 'Toradol', type: 'Tablet', genericName: 'Ketorolac Tromethamine'),
    MedicineRecommendation(name: 'Torsemide', type: 'Tablet', genericName: 'Torsemide'),
    MedicineRecommendation(name: 'Toxilin', type: 'Capsule', genericName: 'Doxycycline'),
    MedicineRecommendation(name: 'Trajenta', type: 'Tablet', genericName: 'Linagliptin'),
    MedicineRecommendation(name: 'Tramadol', type: 'Capsule', genericName: 'Tramadol Hydrochloride'),
    MedicineRecommendation(name: 'Tramazac', type: 'Capsule', genericName: 'Tramadol'),
    MedicineRecommendation(name: 'Tranquil', type: 'Tablet', genericName: 'Alprazolam'),
    MedicineRecommendation(name: 'Trazodone', type: 'Tablet', genericName: 'Trazodone Hydrochloride'),
    MedicineRecommendation(name: 'Trental', type: 'Tablet', genericName: 'Pentoxifylline'),
    MedicineRecommendation(name: 'Tretinoin', type: 'Cream', genericName: 'Tretinoin'),
    MedicineRecommendation(name: 'Triamcinolone', type: 'Ointment', genericName: 'Triamcinolone Acetonide'),
    MedicineRecommendation(name: 'Trileptal', type: 'Tablet', genericName: 'Oxcarbazepine'),
    MedicineRecommendation(name: 'Tryptomer', type: 'Tablet', genericName: 'Amitriptyline'),
    MedicineRecommendation(name: 'Tylenol', type: 'Tablet', genericName: 'Acetaminophen / Paracetamol'),

    // U
    MedicineRecommendation(name: 'Ultracet', type: 'Tablet', genericName: 'Tramadol & Paracetamol'),
    MedicineRecommendation(name: 'Umax', type: 'Tablet', genericName: 'Tamsulosin'),
    MedicineRecommendation(name: 'Unasyn', type: 'Injection', genericName: 'Ampicillin & Sulbactam'),
    MedicineRecommendation(name: 'Uprise-D3', type: 'Capsule', genericName: 'Cholecalciferol (Vitamin D3)'),
    MedicineRecommendation(name: 'Urimax', type: 'Capsule', genericName: 'Tamsulosin Hydrochloride'),
    MedicineRecommendation(name: 'Ursocol', type: 'Tablet', genericName: 'Ursodeoxycholic Acid'),
    MedicineRecommendation(name: 'Ursodeoxycholic Acid', type: 'Tablet', genericName: 'Ursodeoxycholic Acid'),
    MedicineRecommendation(name: 'Urorec', type: 'Capsule', genericName: 'Silodosin'),

    // V
    MedicineRecommendation(name: 'Vagifem', type: 'Pessary', genericName: 'Estradiol'),
    MedicineRecommendation(name: 'Valacyclovir', type: 'Tablet', genericName: 'Valacyclovir Hydrochloride'),
    MedicineRecommendation(name: 'Valium', type: 'Tablet', genericName: 'Diazepam'),
    MedicineRecommendation(name: 'Valparin', type: 'Syrup', genericName: 'Sodium Valproate'),
    MedicineRecommendation(name: 'Valproate Sodium', type: 'Tablet', genericName: 'Sodium Valproate'),
    MedicineRecommendation(name: 'Valsartan', type: 'Tablet', genericName: 'Valsartan'),
    MedicineRecommendation(name: 'Vasotec', type: 'Tablet', genericName: 'Enalapril Maleate'),
    MedicineRecommendation(name: 'Veltam', type: 'Tablet', genericName: 'Tamsulosin'),
    MedicineRecommendation(name: 'Venlafaxine', type: 'Capsule', genericName: 'Venlafaxine Hydrochloride'),
    MedicineRecommendation(name: 'Ventolin', type: 'Inhaler', genericName: 'Salbutamol Sulfate'),
    MedicineRecommendation(name: 'Vepesid', type: 'Capsule', genericName: 'Etoposide'),
    MedicineRecommendation(name: 'Verapamil', type: 'Tablet', genericName: 'Verapamil Hydrochloride'),
    MedicineRecommendation(name: 'Vesicare', type: 'Tablet', genericName: 'Solifenacin Succinate'),
    MedicineRecommendation(name: 'Viagra', type: 'Tablet', genericName: 'Sildenafil Citrate'),
    MedicineRecommendation(name: 'Vibramycin', type: 'Capsule', genericName: 'Doxycycline'),
    MedicineRecommendation(name: 'Vicodin', type: 'Tablet', genericName: 'Hydrocodone & Acetaminophen'),
    MedicineRecommendation(name: 'Vigamox', type: 'Drops', genericName: 'Moxifloxacin Hydrochloride'),
    MedicineRecommendation(name: 'Vildagliptin', type: 'Tablet', genericName: 'Vildagliptin'),
    MedicineRecommendation(name: 'Vimpat', type: 'Tablet', genericName: 'Lacosamide'),
    MedicineRecommendation(name: 'Vitamin C', type: 'Tablet', genericName: 'Ascorbic Acid'),
    MedicineRecommendation(name: 'Vitamin D3', type: 'Capsule', genericName: 'Cholecalciferol'),
    MedicineRecommendation(name: 'Vitamin E', type: 'Capsule', genericName: 'Tocopheryl Acetate'),
    MedicineRecommendation(name: 'Volini Gel', type: 'Gel', genericName: 'Diclofenac, Methyl Salicylate & Menthol'),
    MedicineRecommendation(name: 'Volibo', type: 'Tablet', genericName: 'Voglibose'),
    MedicineRecommendation(name: 'Voglibose', type: 'Tablet', genericName: 'Voglibose'),
    MedicineRecommendation(name: 'Voveran', type: 'Tablet', genericName: 'Diclofenac Sodium'),
    MedicineRecommendation(name: 'Voveran SR', type: 'Tablet', genericName: 'Diclofenac Sodium'),
    MedicineRecommendation(name: 'Vyvanse', type: 'Capsule', genericName: 'Lisdexamfetamine Dimesylate'),

    // W
    MedicineRecommendation(name: 'Warfarin', type: 'Tablet', genericName: 'Warfarin Sodium'),
    MedicineRecommendation(name: 'Wikoryl', type: 'Tablet', genericName: 'Paracetamol, Phenylephrine & Chlorpheniramine'),
    MedicineRecommendation(name: 'Wellbutrin', type: 'Tablet', genericName: 'Bupropion Hydrochloride'),

    // X
    MedicineRecommendation(name: 'Xalatan', type: 'Drops', genericName: 'Latanoprost'),
    MedicineRecommendation(name: 'Xanax', type: 'Tablet', genericName: 'Alprazolam'),
    MedicineRecommendation(name: 'Xarelto', type: 'Tablet', genericName: 'Rivaroxaban'),
    MedicineRecommendation(name: 'Xgeva', type: 'Injection', genericName: 'Denosumab'),
    MedicineRecommendation(name: 'Xifaxan', type: 'Tablet', genericName: 'Rifaximin'),
    MedicineRecommendation(name: 'Xopenex', type: 'Solution', genericName: 'Levalbuterol Hydrochloride'),
    MedicineRecommendation(name: 'Xylometazoline', type: 'Nasal Spray', genericName: 'Xylometazoline'),
    MedicineRecommendation(name: 'Xyzal', type: 'Tablet', genericName: 'Levocetirizine Dihydrochloride'),

    // Y
    MedicineRecommendation(name: 'Yasmin', type: 'Tablet', genericName: 'Drospirenone & Ethinyl Estradiol'),
    MedicineRecommendation(name: 'Yervoy', type: 'Injection', genericName: 'Ipilimumab'),

    // Z
    MedicineRecommendation(name: 'Zantac', type: 'Tablet', genericName: 'Ranitidine Hydrochloride'),
    MedicineRecommendation(name: 'Zebeta', type: 'Tablet', genericName: 'Bisoprolol Fumarate'),
    MedicineRecommendation(name: 'Zenegra', type: 'Tablet', genericName: 'Sildenafil'),
    MedicineRecommendation(name: 'Zerit', type: 'Capsule', genericName: 'Stavudine'),
    MedicineRecommendation(name: 'Zerodol', type: 'Tablet', genericName: 'Aceclofenac'),
    MedicineRecommendation(name: 'Zerodol P', type: 'Tablet', genericName: 'Aceclofenac & Paracetamol'),
    MedicineRecommendation(name: 'Zerodol SP', type: 'Tablet', genericName: 'Aceclofenac, Paracetamol & Serratiopeptidase'),
    MedicineRecommendation(name: 'Zestril', type: 'Tablet', genericName: 'Lisinopril'),
    MedicineRecommendation(name: 'Zetia', type: 'Tablet', genericName: 'Ezetimibe'),
    MedicineRecommendation(name: 'Ziagen', type: 'Tablet', genericName: 'Abacavir Sulfate'),
    MedicineRecommendation(name: 'Zinc', type: 'Tablet', genericName: 'Zinc Supplement'),
    MedicineRecommendation(name: 'Zincovit', type: 'Tablet', genericName: 'Multivitamins & Zinc'),
    MedicineRecommendation(name: 'Zithromax', type: 'Tablet', genericName: 'Azithromycin'),
    MedicineRecommendation(name: 'Zocor', type: 'Tablet', genericName: 'Simvastatin'),
    MedicineRecommendation(name: 'Zocon', type: 'Tablet', genericName: 'Fluconazole'),
    MedicineRecommendation(name: 'Zofer', type: 'Tablet', genericName: 'Ondansetron'),
    MedicineRecommendation(name: 'Zoflut', type: 'Nasal Spray', genericName: 'Fluticasone'),
    MedicineRecommendation(name: 'Zoloft', type: 'Tablet', genericName: 'Sertraline Hydrochloride'),
    MedicineRecommendation(name: 'Zolpidem', type: 'Tablet', genericName: 'Zolpidem Tartrate'),
    MedicineRecommendation(name: 'Zomig', type: 'Tablet', genericName: 'Zolmitriptan'),
    MedicineRecommendation(name: 'Zoral', type: 'Tablet', genericName: 'Acyclovir'),
    MedicineRecommendation(name: 'Zovirax', type: 'Tablet', genericName: 'Acyclovir'),
    MedicineRecommendation(name: 'Zydelig', type: 'Tablet', genericName: 'Idelalisib'),
    MedicineRecommendation(name: 'Zyloprim', type: 'Tablet', genericName: 'Allopurinol'),
    MedicineRecommendation(name: 'Zyprexa', type: 'Tablet', genericName: 'Olanzapine'),
    MedicineRecommendation(name: 'Zyrtec', type: 'Tablet', genericName: 'Cetirizine Hydrochloride'),
  ];

  static const List<String> _popularNames = [
    'Paracetamol',
    'Dolo 650',
    'Amoxicillin',
    'Pantoprazole',
    'Cetirizine',
    'Azithromycin',
    'Ibuprofen',
    'Metformin',
  ];

  /// Returns a curated list of commonly added medicines for empty-input suggestions.
  static List<MedicineRecommendation> getPopularSuggestions({int limit = 8}) {
    final results = <MedicineRecommendation>[];
    for (final name in _popularNames) {
      final lower = name.toLowerCase();
      for (final rec in _recommendations) {
        if (rec.name.toLowerCase() == lower) {
          results.add(rec);
          break;
        }
      }
    }
    return results.take(limit).toList();
  }

  /// Normalizes common OCR substitutions (e.g. 0->o, 1->l, 5->s) for fuzzy lookup.
  static String normalizeOcrWord(String input) {
    return input
        .toLowerCase()
        .replaceAll('0', 'o')
        .replaceAll('1', 'l')
        .replaceAll('|', 'l')
        .replaceAll('5', 's')
        .replaceAll(RegExp(r'[^a-z\s]'), '')
        .trim();
  }

  static int _levenshtein(String a, String b) {
    if (a == b) return 0;
    if (a.isEmpty) return b.length;
    if (b.isEmpty) return a.length;

    final prev = List<int>.generate(b.length + 1, (i) => i);
    final curr = List<int>.filled(b.length + 1, 0);

    for (var i = 1; i <= a.length; i++) {
      curr[0] = i;
      for (var j = 1; j <= b.length; j++) {
        final cost = a[i - 1] == b[j - 1] ? 0 : 1;
        final del = prev[j] + 1;
        final ins = curr[j - 1] + 1;
        final sub = prev[j - 1] + cost;
        curr[j] = del < ins ? (del < sub ? del : sub) : (ins < sub ? ins : sub);
      }
      for (var j = 0; j <= b.length; j++) {
        prev[j] = curr[j];
      }
    }
    return prev[b.length];
  }

  /// Finds the best exact or OCR-typo-tolerant match in the medicine catalogue.
  /// Returns `(match, isExact)` or `null` when nothing is close enough.
  static ({MedicineRecommendation match, bool isExact})? findBestMatch(
    String rawQuery,
  ) {
    final lower = rawQuery.trim().toLowerCase();
    final norm = normalizeOcrWord(rawQuery);
    if (lower.length < 3 || norm.length < 3) return null;

    // 1. Exact brand match
    for (final rec in _recommendations) {
      if (rec.name.toLowerCase() == lower ||
          normalizeOcrWord(rec.name) == norm) {
        return (match: rec, isExact: true);
      }
    }

    // 2. Exact generic match (returns matching generic item if available)
    MedicineRecommendation? genericExact;
    for (final rec in _recommendations) {
      final g = rec.genericName?.toLowerCase();
      if (g != null && (g == lower || normalizeOcrWord(g) == norm)) {
        if (rec.name.toLowerCase() == lower) {
          return (match: rec, isExact: true);
        }
        genericExact ??= rec;
      }
    }
    if (genericExact != null) {
      return (match: genericExact, isExact: true);
    }

    // 3. Fuzzy OCR-tolerant match (prevents false positives on short words)
    if (norm.length < 5) return null;
    final maxAllowedDist = norm.length >= 9 ? 2 : (norm.length >= 6 ? 2 : 1);

    MedicineRecommendation? best;
    var bestDist = maxAllowedDist + 1;

    for (final rec in _recommendations) {
      final nameNorm = normalizeOcrWord(rec.name);
      if ((nameNorm.length - norm.length).abs() <= maxAllowedDist) {
        final d = _levenshtein(norm, nameNorm);
        if (d < bestDist) {
          bestDist = d;
          best = rec;
        }
      }
      final gNorm = rec.genericName != null
          ? normalizeOcrWord(rec.genericName!)
          : '';
      if (gNorm.length >= 5 &&
          (gNorm.length - norm.length).abs() <= maxAllowedDist) {
        final d = _levenshtein(norm, gNorm);
        if (d < bestDist) {
          bestDist = d;
          best = rec;
        }
      }
    }

    if (best != null && bestDist <= maxAllowedDist) {
      return (match: best, isExact: false);
    }
    return null;
  }

  static List<MedicineRecommendation> getSuggestions(
    String query, {
    int limit = 8,
  }) {
    final trimmedQuery = query.trim().toLowerCase();
    if (trimmedQuery.isEmpty) {
      return const [];
    }

    int byLengthThenAlpha(MedicineRecommendation a, MedicineRecommendation b) {
      final lenComp = a.name.length.compareTo(b.name.length);
      if (lenComp != 0) return lenComp;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    }

    final seen = <String>{};
    final ordered = <MedicineRecommendation>[];

    void addAllSorted(List<MedicineRecommendation> items) {
      items.sort(byLengthThenAlpha);
      for (final item in items) {
        if (seen.add(item.name.toLowerCase())) {
          ordered.add(item);
        }
      }
    }

    // 1. Brand prefix matches
    addAllSorted(
      _recommendations
          .where((rec) => rec.name.toLowerCase().startsWith(trimmedQuery))
          .toList(),
    );

    // 2. Generic prefix matches (e.g. typing "paracetamol" finds Dolo 650 / Crocin)
    addAllSorted(
      _recommendations
          .where(
            (rec) =>
                rec.genericName?.toLowerCase().startsWith(trimmedQuery) ?? false,
          )
          .toList(),
    );

    // 3. Brand substring matches
    addAllSorted(
      _recommendations
          .where((rec) => rec.name.toLowerCase().contains(trimmedQuery))
          .toList(),
    );

    // 4. Generic substring matches
    addAllSorted(
      _recommendations
          .where(
            (rec) =>
                rec.genericName?.toLowerCase().contains(trimmedQuery) ?? false,
          )
          .toList(),
    );

    // 5. Fuzzy fallback for typos (e.g. "paracetmol")
    if (ordered.isEmpty && trimmedQuery.length >= 5) {
      final fuzzy = findBestMatch(trimmedQuery);
      if (fuzzy != null) {
        ordered.add(fuzzy.match);
      }
    }

    return ordered.take(limit).toList();
  }
}
