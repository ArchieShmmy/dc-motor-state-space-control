% --- LAB 4 / ΠΕΙΡΑΜΑ 1: Ανοιχτός Βρόχος με Παρατηρητή ---
clc; clearvars -except a; close all;

% 1. Παράμετροι Hardware
V_7805 = 5.48;
Vref_arduino = 5;

% 2. Σταθερές Κινητήρα & Πίνακες (A, B)
km = 247; Tm = 0.495; k_mu = 1/36; k0 = 0.2; kT = 0.0038;
A11 = 0; A12 = (k_mu * k0) / kT;
A21 = 0; A22 = -1 / Tm;
B1 = 0;  B2 = (km * kT) / Tm;

% 3. Κέρδη Παρατηρητή (L)
l1 = 28.9798; 
l2 = 124.1152;

%% Σύνδεση με Arduino
% a = arduino('COM5'); % Αν χρειαστεί βγάλε σχόλιο

% Σταμάτημα κινητήρα για ασφάλεια
analogWrite(a, 6, 0);
analogWrite(a, 9, 0);

% Πίνακες Αποθήκευσης
timeData = [];
yRealData = [];
vRealData = [];
xHat1Data = [];
xHat2Data = [];
uData = []; % ΔΙΟΡΘΩΣΗ: Προστέθηκε πίνακας για το u


% Σταθερή Είσοδος Πειράματος 1
u = 7.0; % Volts

disp('ΠΕΙΡΑΜΑ 1: Πάτα ENTER για να δώσεις σταθερά 7V και να ξεκινήσει ο παρατηρητής.');
pause();

% ΤΡΟΔΟ 
position = analogRead(a, 5);
init_y = 3 * Vref_arduino * position / 1023;

% 4. Αρχικοποίηση Εκτιμώμενων Καταστάσεων
x_hat1 = init_y;
x_hat2 = 0;


tic;
t = 0;
last_time = 0;

while(t < 5)  
    % ΔΙΟΡΘΩΣΗ: Ανανέωση του τρέχοντος χρόνου από το ρολόι (tic)
    t = toc;
    
    % Υπολογισμός χρονικού βήματος dt
    dt = t - last_time;
    if dt == 0; dt = 0.001; end % Προστασία για την πρώτη επανάληψη
    last_time = t;
    
    % 1. Διάβασμα Αισθητήρων (Η ταχύτητα ΜΟΝΟ για επαλήθευση)
	velocity = analogRead(a, 3);
	position = analogRead(a, 5);
	y_real = 3 * Vref_arduino * position / 1023;
    v_real = 2 * (2 * velocity * Vref_arduino / 1023 - V_7805);
    
    % 2. Εξισώσεις Παρατηρητή
    error_est = y_real - x_hat1;
    dx_hat1 = (A11 * x_hat1 + A12 * x_hat2) + (B1 * u) + (l1 * error_est);
    dx_hat2 = (A21 * x_hat1 + A22 * x_hat2) + (B2 * u) + (l2 * error_est);
    
    % 3. Αριθμητική Ολοκλήρωση (Μέθοδος Euler)
    x_hat1 = x_hat1 + (dx_hat1 * dt);
    x_hat2 = x_hat2 + (dx_hat2 * dt);
    
    % 4. Εφαρμογή Σταθερής Τάσης (PWM)
	if u > 0
		analogWrite(a, 6, 0);
		analogWrite(a, 9, min(round(u / 2 * 255 / Vref_arduino), 255));
	else
		analogWrite(a, 9, 0);
		analogWrite(a, 6, min(round(-u / 2 * 255 / Vref_arduino), 255));
	end
	
	% 5. Αποθήκευση
	timeData = [timeData t];
	yRealData = [yRealData y_real];
	vRealData = [vRealData v_real];
    xHat1Data = [xHat1Data x_hat1];
    xHat2Data = [xHat2Data x_hat2];
    uData = [uData u]; % ΔΙΟΡΘΩΣΗ: Αποθήκευση του u
end

analogWrite(a, 6, 0); analogWrite(a, 9, 0);
save('Lab4_Exp1_Results.mat', 'timeData', 'yRealData', 'vRealData', 'xHat1Data', 'xHat2Data', 'uData');

% =========================================================================
% ΠΑΡΑΓΩΓΗ ΓΡΑΦΗΜΑΤΩΝ (ΔΙΟΡΘΩΜΕΝΑ ΟΝΟΜΑΤΑ ΜΕΤΑΒΛΗΤΩΝ)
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
