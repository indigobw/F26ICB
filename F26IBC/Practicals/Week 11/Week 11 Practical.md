#x and y axis grid
x <- rep(1:5, times = 6)[1:26] #I had to add the brackets because the chart
y <- rep(6:1, each = 5)[1:26] #restarted in the last row

#Symbols on the chart
pch_values <- 0:25

# Create the plot
plot(x, y, pch = pch_values, cex = 2.5, xlab = "", ylab = "", xaxt = "n",
     yaxt = "n", ann = FALSE, xlim = c(0.5, 5.25), ylim = c(0.5, 6.5))

#0-25 symbol labeling
text(x, y, labels = pch_values, pos = 2, offset = 0.8)

#Symbols: http://127.0.0.1:30526/graphics/099f0462-b2da-42cf-a125-4513db811fc3.png

#Creating a new graph - Steps over time
hour <- 0:23
steps <- c(540, 370, 700, 670, 620, 650, 860, 480, 930, 1100, 890, 700, 730, 
           680, 600, 620, 800, 1130, 1560, 1330, 1250, 1210, 740, 620) # I estimated the numbers, since the graph isn't the most specific

#Error bar values (approximated)
lower <- c(390, 290, 570, 540, 520, 490, 730, 380, 810, 940, 760, 590, 620, 
           590, 480, 540, 680, 1000, 1400, 1180, 1080, 1010, 660, 520)
upper <- c(680, 450, 830, 800, 740, 800, 1040, 560, 1100, 1280, 1070, 820, 
           850, 780, 700, 730, 920, 1270, 1720, 1480, 1420, 1380, 820, 700)

#Making the line on the graph
plot(hour, steps, type = "o", pch = 16, lwd = 2, cex = 1.3, col = "black",
     xlim = c(-0.5, 22.5), ylim = c(0, 2000), xaxt = "n", yaxt = "n",
     xlab = "", ylab = "", bty = "l")

#Error bars (Had to look up which to use (curve vs arrows))
arrows(hour, lower, hour, upper, angle = 90, code = 3, 
       length = 0.1, lwd = 1.5)

#Label axes (Somehow managed to mess up the time for 20 minutes)
axis(1, at = seq(1, 23, by = 2), labels = paste0(seq(1, 23, by = 2), ":00"), 
     las = 2, cex.axis = 1.2, font = 2)
axis(2, at = seq(0, 2000, by = 500), las = 1, cex.axis = 1.2, font = 2)

#Add title for y-axis
mtext("Steps", side = 2, line = 3, cex = 1.5, font = 2)

#Made Graph: http://127.0.0.1:30526/graphics/c8cde869-f926-43f3-a42e-58f24c19d7a5.png

#Paper citation: Zhang Z, Li Y, Ullah S, Chen L, Ning S, Lu L, Lin W, Li Z. Home Range and Activity Patterns of Free-Ranging Cats: A Case Study from a Chinese University Campus. Animals (Basel). 2022 Apr 28;12(9):1141. doi: 10.3390/ani12091141. PMID: 35565567; PMCID: PMC9103849.
#All images are also separately saved as screenshots in the folder
