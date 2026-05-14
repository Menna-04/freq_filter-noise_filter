function fft_project()
    frequency_radius_gui();

    function fourier_threshold_gui()
        close all;

        im = imread('louvreSin (1).png');
        if size(im,3) == 3
            im = rgb2gray(im);
        end
        freq = fftshift(fft2(im));
        logAmp = log(abs(freq));

        fig1 = figure('Name', 'Fourier Threshold Filter', 'NumberTitle','off', 'Position', [100, 100, 900, 600]);

        slider = uicontrol('Style','slider', ...
                           'Min', 5, 'Max', 15, 'Value', 10.9, ...
                           'Position', [150 20 500 20], ...
                           'Callback', @updateImage);

        textBox = uicontrol('Style','text', ...
                            'Position',[670 20 100 20], ...
                            'String','Threshold: 10.9');

        uicontrol('Style', 'pushbutton', ...
                  'String', 'العودة إلى فلترة التردد', ...
                  'Position', [750 550 120 30], ...
                  'Callback', @(src, event) switch_to_radius());

        updateImage();

        function updateImage(~,~)
            threshold = get(slider, 'Value');
            set(textBox, 'String', ['Threshold: ' num2str(threshold, '%.2f')]);

            spikes = logAmp > threshold;
            filteredFreq = freq;
            filteredFreq(spikes) = 0;


            filteredImage = ifft2(ifftshift(filteredFreq));
            filteredImage = abs(filteredImage);
            filteredImage = uint8(255 * mat2gray(filteredImage));

            subplot(1,3,1); imshow(im, []); title('Original Image'); axis on;
            subplot(1,3,2); imshow(spikes, []); title('Detected Noise'); axis on;
            subplot(1,3,3); imshow(filteredImage, []); title(['Filtered (T = ' num2str(threshold, '%.2f') ')']); axis on;
        end

        function switch_to_radius()
            close(fig1);
            frequency_radius_gui();
        end
    end

    function frequency_radius_gui()
        img = imread('download (9).jpg');
        if size(img,3) == 3
            img = rgb2gray(img);
        end

        fig2 = uifigure('Name', 'Interactive Frequency Filter', 'Position', [100 100 1000 700]);

        uilabel(fig2, 'Text', 'Radius:', 'Position', [30 30 50 22]);
        sld = uislider(fig2, ...
            'Position', [100 40 800 3], ...
            'Limits', [1, 100], ...
            'Value', 20, ...
            'MajorTicks', [0 20 40 60 80 100], ...
            'ValueChangedFcn', @(sld,event) update_plot(sld.Value));

        ax1 = uiaxes(fig2, 'Position', [50 380 400 250]);
        ax2 = uiaxes(fig2, 'Position', [520 380 400 250]);
        ax3 = uiaxes(fig2, 'Position', [50 100 400 250]);
        ax4 = uiaxes(fig2, 'Position', [520 100 400 250]);

        set([ax1, ax2, ax3, ax4], 'Visible', 'off');

        uibutton(fig2, ...
            'Text', 'Noise fillter', ...
            'Position', [850 650 120 30], ...
            'ButtonPushedFcn', @(btn,event) switch_to_threshold());

        update_plot(sld.Value);

        function update_plot(radius)
            ft2 = fft2(img);
            ft = fftshift(ft2);
            [row, col] = size(ft);
            [x, y] = meshgrid(-col/2:col/2-1, -row/2:row/2-1);
            z = sqrt(x.^2 + y.^2);

            cL = z < radius;
            cH = ~cL;

            l_ft = ft .* cL;
            h_ft = ft .* cH;

            low_img = real(ifft2(ifftshift(l_ft)));
            high_img = real(ifft2(ifftshift(h_ft)));

            low_f = uint8(255 * mat2gray(low_img));
            high_f = uint8(255 * mat2gray(high_img));

            imshow(cL, [], 'Parent', ax1); title(ax1, 'Low-frequency filter');
            imshow(cH, [], 'Parent', ax2); title(ax2, 'High-frequency filter');
            imshow(low_f, [], 'Parent', ax3); title(ax3, 'Low-frequency image');
            imshow(high_f, [], 'Parent', ax4); title(ax4, 'High-frequency image');
        end

        function switch_to_threshold()
            close(fig2);
            fourier_threshold_gui();
        end
    end
end
