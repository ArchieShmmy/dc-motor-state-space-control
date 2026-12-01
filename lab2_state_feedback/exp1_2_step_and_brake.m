% --- ΠΕΙΡΑΜΑ 1 ---
clc; clearvars -except a; close all;

% 1. Αρχικοποίηση παραμέτρων
V_7805 = 5.48; 
Vref_arduino = 5;

%κέρδη για ωn = 4r/s:
k1 = 5.7717; %1.0; κερδος θέσης
k2 = 3.1536; %0.5; κέρδος ταχύτητας
kr = 5.7717; %1.0; κερδος αναφορας

% Επιθυμητή θέση (Σταθερή)
y_r = 5; 

% 2. Αρχικοποίηση Arduino (Ξεσχολίασε ό,τι χρειάζεται για τη σύνδεσή σου)
 % delete(instrfind({'Port'}, {'COM5'}));
  % a = arduino('COM5');

% Σταμάτημα κινητήρα για ασφάλεια
analogWrite(a, 6, 0);
analogWrite(a, 9, 0);

%%

% 3. Αρχικοποίηση πινάκων δεδομένων
positionData = [];
velocityData = [];
uData = [];
timeData = [];
yrData = []; %αναφορά για το γράφημα

disp('Βάλε τον κινητήρα στα 2V με το χέρι.');
disp('Σύνδεσε το καλώδιο στον Input Power Amplifier και πάτα ENTER.');
pause();

% 4. Βρόχος Ελέγχου
t = 0;
tic;

while (t < 5)
    % Μέτρηση Καταστάσεων
    velocity = analogRead(a, 3);
    position = analogRead(a, 5);
    
    % Μετατροπή σε Volts
    theta = 3 * Vref_arduino * position / 1023;
    vtacho = 2 * (2 * velocity * Vref_arduino / 1023 - V_7805);

    % Υπολογισμός Σήματος Ελέγχου (Γραμμική Ανάδραση)
    u = -k1 * theta - k2 * vtacho + kr * y_r;

    % Αποστολή PWM
    if u > 0
        analogWrite(a, 6, 0);
        analogWrite(a, 9, min(round(u / 2 * 255 / Vref_arduino), 255));
    else
        analogWrite(a, 9, 0);
        analogWrite(a, 6, min(round(-u / 2 * 255 / Vref_arduino), 255));
    end

    % Ανανέωση χρόνου και πινάκων
    t = toc;
    timeData = [timeData t];
    positionData = [positionData theta];
    velocityData = [velocityData vtacho];
    uData = [uData u];
    yrData = [yrData y_r];
end

% Σταμάτημα κινητήρα μετά τη λήξη
analogWrite(a, 6, 0);
analogWrite(a, 9, 0);

disp('Τέλος βρόχου. Πάτα ENTER για τα γραφήματα.');
pause();

% 5. Γραφήματα
figure(1);
plot(timeData, positionData, 'b', timeData, yrData, 'r--');
grid on
title('Θέση Κινητήρα (Μπλε: Πραγματική, Κόκκινη: Αναφορά)');
xlabel('Χρόνος (s)'); ylabel('Τάση (V)');
ylim([0,6]);

figure(2);
plot(timeData, velocityData);
grid on
title('Ταχύτητα Κινητήρα');
xlabel('Χρόνος (s)'); ylabel('Τάση (V)');

figure(3);
plot(timeData, uData);
grid on
title('Σήμα Ελέγχου (u)');
xlabel('Χρόνος (s)'); ylabel('Τάση (V)');