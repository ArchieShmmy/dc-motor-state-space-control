% --- LAB 4 / ΠΕΙΡΑΜΑ 2: Κλειστός Βρόχος με Παρατηρητή ---
clc; clearvars -except a; close all;

V_7805 = 5.48; Vref_arduino = 5;

% Σταθερές Κινητήρα & Πίνακες (A, B)
km = 247; Tm = 0.495; k_mu = 1/36; k0 = 0.2; kT = 0.0038;
A11 = 0; A12 = (k_mu * k0) / kT;
A21 = 0; A22 = -1 / Tm;
B1 = 0;  B2 = (km * kT) / Tm;

% --- ΚΕΡΔΗ KALYTERA FAINONTAI
l1 = 28.9798;  l2 = 124.1152;     % Κέρδη Παρατηρητή L
k1 = 18;   k2 = 4.7358;      % Κέρδη Ελεγκτή K
kr = k1; %APO SYNARTHSH LAB4

%ΚΕΡΔΗ SAN ΑΠΟ ΣΥΝΑΡΤΗΣΗ LAB 2
% Υπολογισμός κερδών παρατηρητή
%l1 = 29.9798; 
%l2 = 133.6774; 
%k1 = 5.7717; 
%k2 = 3.1536; 
%kr = K1;

y_ref = 5; % Στόχος 5V
analogWrite(a, 6, 0); analogWrite(a, 9, 0);

timeData = []; yRealData = []; vRealData = []; 
xHat1Data = []; xHat2Data = []; uData = [];

disp('Βάλε τον κινητήρα ΧΕΙΡΟΚΙΝΗΤΑ περίπου στα 2V.');
disp('Μετά πάτα ENTER για να ξεκινήσει ο έλεγχος!');
pause();

% ΕΞΥΠΝΗ ΑΡΧΙΚΟΠΟΙΗΣΗ (Διαβάζουμε την πραγματική αρχική θέση)
position = analogRead(a, 5);
init_y = 3 * Vref_arduino * position / 1023;

% Αρχικοποίηση Εκτιμώμενων Καταστάσεων 
x_hat1 = init_y; 
x_hat2 = 0.0;

tic;
t = 0; last_time = 0;

while(t < 5)  
    % ΔΙΟΡΘΩΣΗ 1: Ανανέωση του χρόνου για να μην έχουμε infinite loop
    t = toc;
    
    dt = t - last_time;
    if dt == 0; dt = 0.001; end
    last_time = t;
    
    % 1. Διάβασμα ΜΟΝΟ της Θέσης για τον έλεγχο
	velocity = analogRead(a, 3); % Διαβάζουμε v μόνο για τα plot
	position = analogRead(a, 5);
	y_real = 3 * Vref_arduino * position / 1023;
    v_real = 2 * (2 * velocity * Vref_arduino / 1023 - V_7805);
    
    % 2. Σήμα Ελέγχου ΒΑΣΙΣΜΕΝΟ ΣΤΙΣ ΕΚΤΙΜΗΣΕΙΣ
	u = -k1 * x_hat1 - k2 * x_hat2 + kr * y_ref;
    
    % 3. Εξισώσεις Παρατηρητή με το νέο u
    error_est = y_real - x_hat1;
    dx_hat1 = (A11 * x_hat1 + A12 * x_hat2) + (B1 * u) + (l1 * error_est);
    dx_hat2 = (A21 * x_hat1 + A22 * x_hat2) + (B2 * u) + (l2 * error_est);
    
    % 4. Αριθμητική Ολοκλήρωση Euler (Για τον επόμενο κύκλο)
    x_hat1 = x_hat1 + (dx_hat1 * dt);
    x_hat2 = x_hat2 + (dx_hat2 * dt);
    
    % 5. Εφαρμογή PWM
	if u > 0
		analogWrite(a, 6, 0);
		analogWrite(a, 9, min(round(u / 2 * 255 / Vref_arduino), 255));
	else
		analogWrite(a, 9, 0);
		analogWrite(a, 6, min(round(-u / 2 * 255 / Vref_arduino), 255));
	end
	
	% 6. Αποθήκευση
	timeData = [timeData t];
	yRealData = [yRealData y_real];
	vRealData = [vRealData v_real];
    xHat1Data = [xHat1Data x_hat1];
    xHat2Data = [xHat2Data x_hat2];
    uData = [uData u];
end

analogWrite(a, 6, 0); analogWrite(a, 9, 0);
save('DLab4_Exp2_Results_betterGains', 'timeData', 'yRealData', 'vRealData', 'xHat1Data', 'xHat2Data', 'uData');

% =========================================================================
% ΠΑΡΑΓΩΓΗ ΓΡΑΦΗΜΑΤΩΝ (ΔΙΟΡΘΩΣΗ 2: Σωστά ονόματα μεταβλητών)
% =========================================================================

% --- 1. Διαγράμματα Πραγματικών Καταστάσεων του Συστήματος ---
figure('Name', 'Πραγματικές Καταστάσεις', 'NumberTitle', 'off');
subplot(2,1,1);
plot(timeData, yRealData, 'b', 'LineWidth', 1.5);
title('Πραγματική Θέση (x_1)');
ylabel('Τάση (Volts)'); 
grid on;

subplot(2,1,2);
plot(timeData, vRealData, 'b', 'LineWidth', 1.5);
title('Πραγματική Ταχύτητα (x_2)');
xlabel('Χρόνος (sec)'); 
ylabel('Τάση (Volts)'); 
grid on;

% --- 2. Κοινά διαγράμματα Πραγματικών vs Εκτιμώμενων Καταστάσεων ---
figure('Name', 'Πραγματικές vs Εκτιμώμενες Καταστάσεις', 'NumberTitle', 'off');
subplot(2,1,1);
plot(timeData, yRealData, 'b', 'LineWidth', 1.5); hold on;
plot(timeData, xHat1Data, 'r--', 'LineWidth', 1.5);
title('Θέση: Πραγματική (x_1) vs Εκτιμώμενη (x_1 hat)');
legend('Πραγματική Θέση', 'Εκτιμώμενη Θέση', 'Location', 'best');
ylabel('Τάση (Volts)'); 
grid on;

subplot(2,1,2);
plot(timeData, vRealData, 'b', 'LineWidth', 1.5); hold on;
plot(timeData, xHat2Data, 'r--', 'LineWidth', 1.5);
title('Ταχύτητα: Πραγματική (x_2) vs Εκτιμώμενη (x_2 hat)');
legend('Πραγματική Ταχύτητα', 'Εκτιμώμενη Ταχύτητα', 'Location', 'best');
xlabel('Χρόνος (sec)'); 
ylabel('Τάση (Volts)'); 
grid on;

% --- 3. Διάγραμμα Εισόδου Ελέγχου ---
figure('Name', 'Είσοδος Ελέγχου', 'NumberTitle', 'off');
plot(timeData, uData, 'k', 'LineWidth', 1.5);
title('Είσοδος Ελέγχου u(t)');
xlabel('Χρόνος (sec)'); 
ylabel('Τάση (Volts)'); 
grid on;

% --- 4. Κοινό διάγραμμα Τρέχουσας και Επιθυμητής Θέσης ---
figure('Name', 'Απόκριση Συστήματος', 'NumberTitle', 'off');
plot(timeData, yRealData, 'b', 'LineWidth', 1.5); hold on;
% Δημιουργία διανύσματος για την επιθυμητή θέση y_ref (5V)
plot(timeData, y_ref * ones(size(timeData)), 'g--', 'LineWidth', 2);
title('Απόκριση Συστήματος: Τρέχουσα y(t) vs Επιθυμητή Θέση r(t)');
legend('Τρέχουσα Θέση (y)', 'Επιθυμητή Θέση (r = 5V)', 'Location', 'best');
xlabel('Χρόνος (sec)'); 
ylabel('Τάση (Volts)'); 
grid on;