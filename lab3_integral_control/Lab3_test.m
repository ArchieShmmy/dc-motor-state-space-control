%WN1 = 4 r/s: k1 = 17.3150; k2 = 5.2632; ki = 23.0866;
%wn2 = 2:
clc
% This must be calculated according to lab information
V_7805 = 5.48;
Vref_arduino = 5;

% εισαγωγή θεωρητικών κερδών για LAB 3 (Δυναμική Ανάδραση):
k1 = 4.3287;
k2 = 2.0989;
ki = 2.8858;
% Δεν χρειαζόμαστε πλέον το kr!

%% Code to clear arduino variable if necessary
% clear
% delete(instrfind({'Port'}, {'COM7'}));
a = arduino('COM5'); % ΒΓΑΛΕ ΤΟ ΣΧΟΛΙΟ ΚΑΙ ΒΑΛΕ ΤΗ ΣΩΣΤΗ ΘΥΡΑ

%%
% OUTPUT ZERO CONTROL SIGNAL TO STOP MOTOR  %
analogWrite(a, 6, 0);
analogWrite(a, 9, 0);

% Initialize matrix to fill with information
positionData = [];
velocityData = [];
uData = [];
timeData = [];
zData = [];

% Μεταβλητές για τον υπολογισμό του ολοκληρωτή (LAB 3)
z_int = 0;       

% Set the desired position
y_r = 5;

% Set initial time to zero
t = 0;

% CLOSE ALL PREVIOUS FIGURES FROM SCREEN
close all

% WAIT A KEY TO PROCEED
disp(['Connect cable from Arduino to Input Power Amplifier and then press enter to start controller']);
pause()

% START CLOCK
tic
 
while(t<5)  
    % Υπολογισμός χρονικού βήματος dt για την ολοκλήρωση
    
    dt = toc - t;
    t = toc;
    
	velocity = analogRead(a, 3);
	position = analogRead(a, 5);

    %1 υπολογισμός των καταστάσεων σε Volts (x1 = θέση, x2 = ταχύτητα)
	theta = 3 * Vref_arduino * position / 1023;
    vtacho = 2 * (2 * velocity * Vref_arduino / 1023 - V_7805);

    % --- Υπολογισμός Ολοκληρώματος Σφάλματος ---
    z_int = z_int + (theta - y_r) * dt;

    %2 υπολογισμός Σήματος Ελέγχου u (Δυναμική Ανάδραση Καταστάσεων)
	u = -k1 * theta - k2 * vtacho - ki * z_int;

    %4 Αποστολή του σήματος ελέγχου (PWM) στον ενισχυτή
	if u > 0
		analogWrite(a, 6, 0);
		analogWrite(a, 9, min(round(u / 2 * 255 / Vref_arduino), 255));
	else
		analogWrite(a, 9, 0);
		analogWrite(a, 6, min(round(-u / 2 * 255 / Vref_arduino), 255));
	end
	
	% Update matrices with information    
	timeData = [timeData t];
	positionData = [positionData theta];
	velocityData = [velocityData vtacho];
    uData = [uData u];
    zData = [zData z_int];
end

% OUTPUT ZERO CONTROL SIGNAL TO STOP MOTOR  %
analogWrite(a, 6, 0);
analogWrite(a, 9, 0);

disp(['End of control Loop. Press enter to see diagramms']);
pause();

figure(1)
plot(timeData, positionData, 'b', timeData, y_r * ones(size(timeData)), 'r--');
grid on; % Προσθήκη πλέγματος
title('Position (Blue: Actual, Red: Reference)')
xlabel('Time (s)'); ylabel('Voltage (V)');

figure(2)
plot(timeData, velocityData);
grid on; % Προσθήκη πλέγματος
title('Velocity')
xlabel('Time (s)'); ylabel('Voltage (V)');

figure(3)
plot(timeData, uData);
grid on; % Προσθήκη πλέγματος
title('Control Signal (u)')
xlabel('Time (s)'); ylabel('Voltage (V)');

figure(4)
plot(timeData, zData, 'k'); % 'k' για μαύρο χρώμα, ή ό,τι άλλο θες
grid on;
title('State Variable z (Integral of Error)')
xlabel('Time (s)'); ylabel('Voltage-sec');

